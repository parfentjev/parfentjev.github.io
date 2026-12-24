---
title: "How to handle decimal numbers in form params with WireMock"
date: "2025-07-31T03:33:40.499Z"
description: "How to match decimal form parameters in WireMock when the same amount can arrive as 10.5 or 10.50."
tags: ["API", "Java", "Testing"]
---

Suppose we're testing a shop that shows prices in the customer's currency. For an item priced at €10.50, the test configures WireMock to answer a request to `POST /convert` with `{"converted_amount": 8.2}`. The test then asks the shop for the item's price in pounds. The shop sends the amount to WireMock as a form parameter, reads the reply, and returns £8.20 to the customer. That's the price the test checks.

Here's where decimals matter. If the stub expects `amount=10.50` and the shop sends `amount=10.5`, an exact string comparison fails even though both amounts represent the same price.

The stubs can be configured in many ways. Here's an example from [the official documentation](https://wiremock.org/docs/request-matching/):

```java
stubFor(any(urlPathEqualTo("/everything"))
  .withHeader("Accept", containing("xml"))
  .withCookie("session", matching(".*12345.*"))
  .withQueryParam("search_term", equalTo("WireMock"))
  .withBasicAuth("jeff@example.com", "jeffteenjefftyjeff")
  .withRequestBody(equalToXml("<search-results />"))
  .withRequestBody(matchingXPath("//search-results"))
  .withMultipartRequestBody(
  	aMultipart()
  		.withName("info")
  		.withHeader("Content-Type", containing("charset"))
  		.withBody(equalToJson("{}"))
  )
  .withClientIp(equalTo("127.0.0.1"))
  .willReturn(aResponse()));
```

In this post, I want to cover a case I dealt with recently: form data with decimal numbers.

A server often retrieves data from other services and databases, then converts it between types as it passes through different layers. Because compilers, runtimes, languages, libraries, and operating systems perform these conversions slightly differently, a value like `10.50` can become `10.5` and vice versa. Both values mean 10 euros and 50 cents to us. A test that compares form values as strings sees two different values.

## Scenario

Consider the following scenario:

1. The user opens a webpage.
2. A web app makes an API call to retrieve items based on the current category, ordering, filtering, and so on.
3. It then calls another service to get details about these items, including their prices in the user's currency.
4. Finally, the web app renders this data.

If our goal is to validate how the endpoint from step 3 works, we can:

1. Add a few items to the database.
2. Call the endpoint with several item IDs.
3. Validate the response.

Since our service under test only knows an item's price in EUR, it must call an external converter. With WireMock acting as the converter, the test consists of four steps:

1. Adding a few items to the database.
2. Configuring WireMock to return `8.2` for requests to `/convert`.
3. Calling the endpoint with several item IDs.
4. Validating the response.
   * Check that the price in the user's currency is 8.2. This confirms that the service passed the value back to the user.

```java
@Test
public void multipleRequestsSuccess() {
  // Add a stub that always returns 8.2 for requests to /convert
  var responseDefinition = WireMock.aResponse()
      .withHeader("content-type", "application/json")
      .withBody("{""converted_amount"": 8.2}");
  wireMock.stubFor(WireMock.post("/convert").willReturn(responseDefinition));

  var userCurrency = "GBP";
  var itemsOnPage = List.of(1L, 2L);

  // Use fetchItems to call the service under test, which returns List<ItemDto>
  var response = fetchItems(userCurrency, itemsOnPage);
  Assert.assertEquals(response.size(), 2);
  // Validate values for item 1
  Assert.assertListContains(
      response,
      itemDto -> itemDto.id() == 1L
          && itemDto.price().compareTo(itemIdPriceMap.get(1L)) == 0
          && itemDto.priceInUserCurrency().compareTo(BigDecimal.valueOf(8.2)) == 0,
      "item 1 not found");
  // Validate values for item 2
  Assert.assertListContains(
      response,
      itemDto -> itemDto.id() == 2L
          && itemDto.price().compareTo(itemIdPriceMap.get(2L)) == 0
          && itemDto.priceInUserCurrency().compareTo(BigDecimal.valueOf(8.2)) == 0,
      "item 2 not found");
}
```

However, we can't be sure the service correctly maps converted prices to their respective items if we use a single stub that always returns `8.2`, regardless of the request parameters.

To address the problem, we can add two stubs with distinct return values:

```java
@Test
public void multipleRequestsFailing() {
  // Add a stub that always returns 8.2 for requests to /convert
  var responseDefinition1 = WireMock.aResponse()
      .withHeader("content-type", "application/json")
      .withBody("{""converted_amount"": 8.2}");
  wireMock.stubFor(WireMock.post("/convert").willReturn(responseDefinition1));

  // Add a stub that always returns 10.2 for requests to /convert
  var responseDefinition2 = WireMock.aResponse()
      .withHeader("content-type", "application/json")
      .withBody("{""converted_amount"": 10.2}");
  wireMock.stubFor(WireMock.post("/convert").willReturn(responseDefinition2));

  var userCurrency = "GBP";
  var itemsOnPage = List.of(1L, 2L);

  var response = fetchItems(userCurrency, itemsOnPage);
  Assert.assertEquals(response.size(), 2);
  Assert.assertListContains(
      response,
      itemDto -> itemDto.id() == 1L
          && itemDto.price().compareTo(itemIdPriceMap.get(1L)) == 0
          && itemDto.priceInUserCurrency().compareTo(BigDecimal.valueOf(8.2)) == 0,
      "item 1 not found");
  Assert.assertListContains(
      response,
      itemDto -> itemDto.id() == 2L
          && itemDto.price().compareTo(itemIdPriceMap.get(2L)) == 0
          // Now we expect different priceInUserCurrency for item 2
          && itemDto.priceInUserCurrency().compareTo(BigDecimal.valueOf(10.2)) == 0,
      "item 2 not found");
}
```

But WireMock will simply use `responseDefinition2` for both requests because the most recently added stub wins.

To fix this, we need to tell WireMock which stub applies to each request. In a test database with distinct or randomized prices, we can rely on the price values:

```java
@Test
public void multipleRequestsStillFailing() {
  var responseDefinition1 = WireMock.aResponse()
      .withHeader("content-type", "application/json")
      .withBody("{""converted_amount"": 8.2}");
  wireMock.stubFor(WireMock.post("/convert")
      // Check that in request form params, amount=10.50
      // Assuming that in our database that's the price of item 1
      .withFormParam("amount", WireMock.equalTo("10.50"))
      // And only then return this response definition
      .willReturn(responseDefinition1));

  var responseDefinition2 = WireMock.aResponse()
      .withHeader("content-type", "application/json")
      .withBody("{""converted_amount"": 10.2}");
  wireMock.stubFor(WireMock.post("/convert")
      // Check that in request form params, amount=12.50
      // Assuming that in our database that's the price of item 2
      .withFormParam("amount", WireMock.equalTo("12.50"))
      // And only then return this response definition
      .willReturn(responseDefinition2));

  var userCurrency = "GBP";
  var itemsOnPage = List.of(1L, 2L);

  var response = fetchItems(userCurrency, itemsOnPage);
  Assert.assertEquals(response.size(), 2);
  Assert.assertListContains(
      response,
      itemDto -> itemDto.id() == 1L
          && itemDto.price().compareTo(itemIdPriceMap.get(1L)) == 0
          && itemDto.priceInUserCurrency().compareTo(BigDecimal.valueOf(8.2)) == 0,
      "item 1 not found");
  Assert.assertListContains(
      response,
      itemDto -> itemDto.id() == 2L
          && itemDto.price().compareTo(itemIdPriceMap.get(2L)) == 0
          && itemDto.priceInUserCurrency().compareTo(BigDecimal.valueOf(10.2)) == 0,
      "item 2 not found");
}
```

This might work on your machine but then fail in a CI pipeline with an error like this:

```text
| Closest Stub         | Request          |
|----------------------|------------------|
| POST                 | POST             |
| /convert             | /convert         |
| Form: amount = 10.50 | amount: 10.5     <<<<< Form data mismatch |
```

Our stub expected a string value of `10.50`, but the server sent `10.5`. These strings aren't equal. WireMock doesn't know how to handle this request.

## Regular expression

We could use a regular expression [(source)](https://wiremock-community.slack.com/archives/C03N1E6HFPY/p1753894557057219?thread_ts=1753815988.835499&cid=C03N1E6HFPY) that covers both formats:

```regex
^10.5[0]?$
```

But in Java, we typically store monetary values with `BigDecimal`. In our tests, we generate random amounts, put them into a database, and use them in stubs and API models. `BigDecimal` is an accurate and reliable class. Generating regexes for random values wouldn't be that straightforward.

## Solution

Since form values are strings, WireMock's `withFormParam` method accepts a string matcher. We can build on top of it to handle decimal values properly:

```java
public class BigDecimalMatcher extends StringValuePattern {
  public BigDecimalMatcher(@JsonProperty("equalToBigDecimal") BigDecimal value) {
    super(value.toString());
  }

  @Override
  public MatchResult match(String value) {
    var expectedValue = new BigDecimal(getExpected());
    var actualValue = new BigDecimal(value);

    return expectedValue.compareTo(actualValue) == 0 ? MatchResult.exactMatch() : MatchResult.noMatch();
  }

  public static BigDecimalMatcher equalTo(BigDecimal value) {
    return new BigDecimalMatcher(value);
  }
}
```

This class extends `StringValuePattern`, making it compatible with `withFormParam`. But instead of comparing strings, its `match` method converts both the actual and expected values to `BigDecimal` and compares them. Here’s how [the Java documentation](https://docs.oracle.com/en/java/javase/21/docs/api//java.base/java/math/BigDecimal.html#compareTo(java.math.BigDecimal)) describes the comparison:

> Two BigDecimal objects that are equal in value but have a different scale (like 2.0 and 2.00) are considered equal by this method. Such values are in the same cohort.

Now, we simply apply this matcher in our test:

```java
@Test
public void fetchItemsNowWorking() {
  var responseDefinition1 = WireMock.aResponse()
      .withHeader("content-type", "application/json")
      .withBody("{""converted_amount"": 8.2}");
  wireMock.stubFor(WireMock.post("/convert")
      // Use BigDecimalMatcher to compare two amounts
      .withFormParam("amount", BigDecimalMatcher.equalTo(itemIdPriceMap.get(1L)))
      .willReturn(responseDefinition1));

  var responseDefinition2 = WireMock.aResponse()
      .withHeader("content-type", "application/json")
      .withBody("{""converted_amount"": 10.2}");
  wireMock.stubFor(WireMock.post("/convert")
      // Use BigDecimalMatcher to compare two amounts
      .withFormParam("amount", BigDecimalMatcher.equalTo(itemIdPriceMap.get(2L)))
      .willReturn(responseDefinition2));

  var userCurrency = "GBP";
  var itemsOnPage = List.of(1L, 2L);

  var response = fetchItems(userCurrency, itemsOnPage);
  Assert.assertEquals(response.size(), 2);
  Assert.assertListContains(
      response,
      itemDto -> itemDto.id() == 1L
          && itemDto.price().compareTo(itemIdPriceMap.get(1L)) == 0
          && itemDto.priceInUserCurrency().compareTo(BigDecimal.valueOf(8.2)) == 0,
      "item 1 not found");
  Assert.assertListContains(
      response,
      itemDto -> itemDto.id() == 2L
          && itemDto.price().compareTo(itemIdPriceMap.get(2L)) == 0
          && itemDto.priceInUserCurrency().compareTo(BigDecimal.valueOf(10.2)) == 0,
      "item 2 not found");
}
```

## Conclusion

That's a lot of text for a rather small issue! Still, I find step-by-step explanations more useful both when I write and when I read other people's posts.

I did a sanity check on WireMock's Slack: had I missed an easier built-in way to handle this? The only alternative I found was the regular expression discussed above.

My solution has a few silly conversions because tests work with `BigDecimal`, but `StringValuePattern` expects a `String`, so `BigDecimalMatcher` jumps between two data types. However, the cost of these operations is negligible in regression tests. What's important is that it simplifies test implementation and follows the same pattern as the matchers that the stub builder already offers.
