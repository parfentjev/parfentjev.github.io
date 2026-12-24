---
title: "Why EP & BVA test techniques work"
date: "2024-04-17T14:11:21Z"
tags: ["QA", "Testing"]
---

Software developers use predicates to alter the execution path of a program. I'll use smaller bounds to illustrate the requirement.

> Any integer that is greater than or equal to -10 and less than or equal to 10 is accepted by the program.

When the program receives an input, it is supposed to check whether the input falls within the allowed range. If it does, the value is accepted; otherwise, it is rejected. Implementation 1 enforces this requirement as follows:

```javascript
if (userInput >= -10 && userInput <= 10) {
  // accept
}
```

These two predicates control the behavior for _all_ integers from -10 to 10. Hence, a single mistake can introduce a bug:

```javascript
if (userInput > -10 && userInput <= 10) {
  // accept
}
```

Here, I changed the first predicate from `>= -10` to `> -10`, and now the value -10 will be rejected by the program. Mistakes like this one make bugs more likely near partition boundaries, which is why Boundary Value Analysis is so important.

Hopefully, these code snippets also illustrate why Equivalence Partitioning and BVA are often combined. Consider the original check again.

```javascript
if (userInput >= -10 && userInput <= 10) {
  // accept
}
```

One would have to try _very_ hard to make this check reject 8 while still accepting every other integer from -10 to 10!

## Cheat sheet

The first table uses the lower bound from the example. Each later table takes a different comparison as the requirement. In each table, version 1 gives the expected result for every input. The next five versions change the operator; the last two move the boundary by one integer.

Read across a row to see which tests catch that fault. A **TRUE** or **FALSE** in bold means that the result differs from version 1. Read down a column to see which faults that one input catches. To choose a test set, select columns until every faulty row has at least one bold result among them.

ON is the boundary itself. For a one-sided range, OFF is the adjacent integer on the opposite side of the accept/reject decision from ON. IN and OUT sample farther inside and outside the accepted range. For equality and inequality, both neighbors are OFF. Farther values on either side are OUT for equality and IN for inequality.

### Requirement `i >= -10`

| Version | Predicate | -10 (ON) | -11 (OFF) | -15 (OUT) | -5 (IN) |
| --- | --- | --- | --- | --- | --- |
| 1 (correct) | `i >= -10` | true | false | false | true |
| 2 | `i > -10` | **FALSE** | false | false | true |
| 3 | `i < -10` | **FALSE** | **TRUE** | **TRUE** | **FALSE** |
| 4 | `i <= -10` | true | **TRUE** | **TRUE** | **FALSE** |
| 5 | `i == -10` | true | false | false | **FALSE** |
| 6 | `i != -10` | **FALSE** | **TRUE** | **TRUE** | true |
| 7 | `i >= -11` | true | **TRUE** | false | true |
| 8 | `i >= -9` | **FALSE** | false | false | true |

A minimum test set is **-10 (ON)**, **-11 (OFF)** and **-5 (IN)**.

Read down the ON column. A strict `>` rejects −10, so testing exactly at the boundary catches that mistake. Now look at the equality check. It accepts −10 just as the requirement does, but rejects −5. The OFF input catches a different mistake: moving the lower limit down by one admits −11. Every fault the OUT input catches is already exposed by one of those three tests.

### Requirement `i > 10`

| Version | Predicate | 10 (ON) | 11 (OFF) | 5 (OUT) | 15 (IN) |
| --- | --- | --- | --- | --- | --- |
| 1 (correct) | `i > 10` | false | true | false | true |
| 2 | `i >= 10` | **TRUE** | true | false | true |
| 3 | `i < 10` | false | **FALSE** | **TRUE** | **FALSE** |
| 4 | `i <= 10` | **TRUE** | **FALSE** | **TRUE** | **FALSE** |
| 5 | `i == 10` | **TRUE** | **FALSE** | false | **FALSE** |
| 6 | `i != 10` | false | true | **TRUE** | true |
| 7 | `i > 9` | **TRUE** | true | false | true |
| 8 | `i > 11` | false | **FALSE** | false | true |

A minimum test set is **10 (ON)**, **11 (OFF)** and **5 (OUT)**.

### Requirement `i < 10`

| Version | Predicate | 10 (ON) | 9 (OFF) | 15 (OUT) | 5 (IN) |
| --- | --- | --- | --- | --- | --- |
| 1 (correct) | `i < 10` | false | true | false | true |
| 2 | `i >= 10` | **TRUE** | **FALSE** | **TRUE** | **FALSE** |
| 3 | `i > 10` | false | **FALSE** | **TRUE** | **FALSE** |
| 4 | `i <= 10` | **TRUE** | true | false | true |
| 5 | `i == 10` | **TRUE** | **FALSE** | false | **FALSE** |
| 6 | `i != 10` | false | true | **TRUE** | true |
| 7 | `i < 9` | false | **FALSE** | false | true |
| 8 | `i < 11` | **TRUE** | true | false | true |

A minimum test set is **10 (ON)**, **9 (OFF)** and **15 (OUT)**.

### Requirement `i <= 10`

| Version | Predicate | 10 (ON) | 11 (OFF) | 15 (OUT) | 5 (IN) |
| --- | --- | --- | --- | --- | --- |
| 1 (correct) | `i <= 10` | true | false | false | true |
| 2 | `i >= 10` | true | **TRUE** | **TRUE** | **FALSE** |
| 3 | `i > 10` | **FALSE** | **TRUE** | **TRUE** | **FALSE** |
| 4 | `i < 10` | **FALSE** | false | false | true |
| 5 | `i == 10` | true | false | false | **FALSE** |
| 6 | `i != 10` | **FALSE** | **TRUE** | **TRUE** | true |
| 7 | `i <= 9` | **FALSE** | false | false | true |
| 8 | `i <= 11` | true | **TRUE** | false | true |

A minimum test set is **10 (ON)**, **11 (OFF)** and **5 (IN)**.

### Requirement `i == 10`

| Version | Predicate | 10 (ON) | 9 (OFF) | 11 (OFF) | 5 (OUT) | 15 (OUT) |
| --- | --- | --- | --- | --- | --- | --- |
| 1 (correct) | `i == 10` | true | false | false | false | false |
| 2 | `i >= 10` | true | false | **TRUE** | false | **TRUE** |
| 3 | `i > 10` | **FALSE** | false | **TRUE** | false | **TRUE** |
| 4 | `i < 10` | **FALSE** | **TRUE** | false | **TRUE** | false |
| 5 | `i <= 10` | true | **TRUE** | false | **TRUE** | false |
| 6 | `i != 10` | **FALSE** | **TRUE** | **TRUE** | **TRUE** | **TRUE** |
| 7 | `i == 9` | **FALSE** | **TRUE** | false | false | false |
| 8 | `i == 11` | **FALSE** | false | **TRUE** | false | false |

A minimum test set is **9 (OFF)** and **11 (OFF)**.

### Requirement `i != 10`

| Version | Predicate | 10 (ON) | 9 (OFF) | 11 (OFF) | 5 (IN) | 15 (IN) |
| --- | --- | --- | --- | --- | --- | --- |
| 1 (correct) | `i != 10` | false | true | true | true | true |
| 2 | `i >= 10` | **TRUE** | **FALSE** | true | **FALSE** | true |
| 3 | `i > 10` | false | **FALSE** | true | **FALSE** | true |
| 4 | `i < 10` | false | true | **FALSE** | true | **FALSE** |
| 5 | `i <= 10` | **TRUE** | true | **FALSE** | true | **FALSE** |
| 6 | `i == 10` | **TRUE** | **FALSE** | **FALSE** | **FALSE** | **FALSE** |
| 7 | `i != 9` | **TRUE** | **FALSE** | true | true | true |
| 8 | `i != 11` | **TRUE** | true | **FALSE** | true | true |

A minimum test set is **9 (OFF)** and **11 (OFF)**.

## Recommendation

[Practical Test Design](https://www.oreilly.com/library/view/practical-test-design/9781780174723/) is a fantastic book on the subject. It presents a wide range of test design techniques along with a thorough analysis of why they work. The authors reference various papers, research studies, and other books, giving readers deeper insight into the subject. If you earn your living by creating test cases, this book is definitely worth reading.
