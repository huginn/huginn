# Keep each OPML feed with its category

A Website Agent can emit one Event per feed, including the name of its
nearest category. For example, the following file has two feeds under
News and one in a nested Local folder.

```xml
<opml version="2.0">
  <body>
    <outline text="News">
      <outline text="First" xmlUrl="https://example.org/first.xml"/>
      <outline text="Second" xmlUrl="https://example.org/second.xml"/>
      <outline text="Local">
        <outline text="Third" xmlUrl="https://example.org/third.xml"/>
      </outline>
    </outline>
  </body>
</opml>
```

Use these Website Agent options, replacing the URL with your OPML file.

```json
{
  "expected_update_period_in_days": "365",
  "url": "https://example.org/subscriptions.opml",
  "type": "xml",
  "mode": "on_change",
  "extract": {
    "category": {
      "xpath": "//outline[@xmlUrl]",
      "value": "string(ancestor::outline[@text][1]/@text)"
    },
    "feed": {
      "xpath": "//outline[@xmlUrl]",
      "value": "@xmlUrl"
    }
  }
}
```

Both fields start from the same feed nodes. Each `value` is evaluated
relative to its feed, so the first two Events get `News` and the third
gets `Local`. A feed outside any named folder gets an empty category.
Using `repeat` would copy the first category onto every feed.

A downstream Agent can use `{{ category }}` and `{{ feed }}` separately.
