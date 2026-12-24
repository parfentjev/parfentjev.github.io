const dateFormat = new Intl.DateTimeFormat("en-GB", { dateStyle: "long", timeZone: "UTC" });

export default function (config) {
  for (const file of ["index.html", "style.css", "favicon.ico", "CNAME"]) {
    config.addPassthroughCopy({ [file]: file });
  }
  config.addFilter("displayDate", date => dateFormat.format(date));
  config.addFilter("isoDate", date => date.toISOString().slice(0, 10));
  return { dir: { input: "notes-src", output: "_site" } };
}
