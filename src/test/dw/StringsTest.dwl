%dw 2.0
import * from dw::test::Tests
import * from dw::test::Asserts

import * from utilities::Strings
---
"Strings" describedBy [

    "isNotBlank" describedBy [
        "It should detect non-blank, blank and null values" in do {
            [isNotBlank("Mule"), isNotBlank("   "), isNotBlank(""), isNotBlank(null)] must equalTo([true, false, false, false])
        }
    ],

    "defaultIfBlank" describedBy [
        "It should return the default for blank or null values" in do {
            [defaultIfBlank("   ", "N/A"), defaultIfBlank(null, "N/A"), defaultIfBlank("x", "N/A")] must equalTo(["N/A", "N/A", "x"])
        }
    ],

    "splitWords" describedBy [
        "It should split mixed separators, camelCase and acronyms" in do {
            splitWords("customerID_value-XMLHttpRequest") must equalTo(["customer", "ID", "value", "XML", "Http", "Request"])
        },
        "It should return an empty array for blank or null input" in do {
            [splitWords(""), splitWords("  --  "), splitWords(null)] must equalTo([[], [], []])
        }
    ],

    "capitalizeFirst" describedBy [
        "It should upper-case only the first character" in do {
            [capitalizeFirst("dataWeave"), capitalizeFirst("a"), capitalizeFirst(""), capitalizeFirst(null)] must equalTo(["DataWeave", "A", "", null])
        }
    ],

    "case conversions" describedBy [
        "toCamelCase" in do {
            [toCamelCase("first_name"), toCamelCase("First Name"), toCamelCase("ORDER-ID"), toCamelCase(null)] must equalTo(["firstName", "firstName", "orderId", null])
        },
        "toPascalCase" in do {
            [toPascalCase("order-line-item"), toPascalCase("orderLineItem")] must equalTo(["OrderLineItem", "OrderLineItem"])
        },
        "toSnakeCase" in do {
            [toSnakeCase("firstName"), toSnakeCase("HTTPStatusCode"), toSnakeCase("already_snake")] must equalTo(["first_name", "http_status_code", "already_snake"])
        },
        "toKebabCase" in do {
            toKebabCase("OrderLineItem") must equalTo("order-line-item")
        },
        "toConstantCase" in do {
            toConstantCase("maxRetryCount") must equalTo("MAX_RETRY_COUNT")
        },
        "toTitleCase" in do {
            [toTitleCase("hello   WORLD, from mule"), toTitleCase("  "), toTitleCase(null)] must equalTo(["Hello World, From Mule", "", null])
        }
    ],

    "truncate" describedBy [
        "It should cut long strings and append the suffix within the limit" in do {
            truncate("The quick brown fox", 10) must equalTo("The qui...")
        },
        "It should keep strings that fit" in do {
            truncate("Short", 10) must equalTo("Short")
        },
        "It should support a custom suffix" in do {
            truncate("The quick brown fox", 9, "…") must equalTo("The quic…")
        },
        "It should handle limits smaller than the suffix and null" in do {
            [truncate("abcdef", 2), truncate("abcdef", 0), truncate(null, 5)] must equalTo(["..", "", null])
        }
    ],

    "normalizeWhitespace" describedBy [
        "It should trim and collapse whitespace" in do {
            normalizeWhitespace("  123   Main \n Street ") must equalTo("123 Main Street")
        }
    ],

    "removeSpecialChars" describedBy [
        "It should keep only letters, digits and whitespace" in do {
            removeSpecialChars("Order #123 (urgent)!") must equalTo("Order 123 urgent")
        }
    ],

    "slugify" describedBy [
        "It should build a URL-friendly slug" in do {
            slugify("  Hello World: DataWeave 2.0! ") must equalTo("hello-world-dataweave-2-0")
        }
    ],

    "stripHtml" describedBy [
        "It should remove tags and keep text" in do {
            stripHtml("<p>Hello <b>World</b></p>") must equalTo("Hello World")
        }
    ],

    "initials" describedBy [
        "It should build upper-case initials" in do {
            initials("john ronald tolkien") must equalTo("JRT")
        }
    ],

    "equalsIgnoreCase" describedBy [
        "It should compare ignoring case" in do {
            [equalsIgnoreCase("ACTIVE", "active"), equalsIgnoreCase("a", "b"), equalsIgnoreCase(null, null)] must equalTo([true, false, true])
        }
    ],

    "containsIgnoreCase" describedBy [
        "It should search ignoring case" in do {
            [containsIgnoreCase("Payment FAILED: timeout", "failed"), containsIgnoreCase("abc", "x"), containsIgnoreCase(null, "x")] must equalTo([true, false, false])
        }
    ],

    "splitAndTrim" describedBy [
        "It should split, trim and drop empty items" in do {
            splitAndTrim(" red, green ,, blue ") must equalTo(["red", "green", "blue"])
        },
        "It should treat the separator literally" in do {
            splitAndTrim("a | b.c | d", "|") must equalTo(["a", "b.c", "d"])
        },
        "It should return an empty array for null" in do {
            splitAndTrim(null) must equalTo([])
        }
    ]
]
