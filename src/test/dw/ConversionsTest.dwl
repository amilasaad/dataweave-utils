%dw 2.0
import * from dw::test::Tests
import * from dw::test::Asserts

import * from utilities::Conversions
---
"Conversions" describedBy [

    "parseBoolean" describedBy [
        "It should recognize true values" in do {
            ["true", " YES ", "y", "1", "On", true, 5] map parseBoolean($) must equalTo([true, true, true, true, true, true, true])
        },
        "It should recognize false values" in do {
            ["false", "No", "n", "0", "OFF", false, 0] map parseBoolean($) must equalTo([false, false, false, false, false, false, false])
        },
        "It should return the default for unknown values" in do {
            [parseBoolean("maybe"), parseBoolean("maybe", true), parseBoolean(null, true)] must equalTo([false, true, true])
        }
    ],

    "parseJsonOrDefault" describedBy [
        "It should parse valid JSON" in do {
            parseJsonOrDefault("{\"id\": 1, \"tags\": [\"a\"]}") must equalTo({ id: 1, tags: ["a"] })
        },
        "It should return the default for invalid or blank input" in do {
            [parseJsonOrDefault("not json", {}), parseJsonOrDefault("", "empty"), parseJsonOrDefault(null)] must equalTo([{}, "empty", null])
        }
    ],

    "toJsonString" describedBy [
        "It should write single-line JSON by default" in do {
            toJsonString({ id: 1, tags: ["a", "b"] }) must equalTo("{\"id\": 1,\"tags\": [\"a\",\"b\"]}")
        },
        "It should indent when pretty is true" in do {
            (toJsonString({ id: 1 }, true) contains "\n") must equalTo(true)
        }
    ],

    "toQueryString" describedBy [
        "It should encode values, skip nulls and repeat arrays" in do {
            toQueryString({ q: "red shoes", page: 2, size: null, tag: ["new", "sale"] }) must equalTo("q=red%20shoes&page=2&tag=new&tag=sale")
        },
        "It should encode reserved characters" in do {
            toQueryString({ "redirect uri": "https://a.com/?x=1&y=2" }) must equalTo("redirect%20uri=https%3A%2F%2Fa.com%2F%3Fx%3D1%26y%3D2")
        },
        "It should return an empty string for an empty object" in do {
            toQueryString({}) must equalTo("")
        }
    ],

    "parseQueryString" describedBy [
        "It should decode values and group repeated keys" in do {
            parseQueryString("?q=red+shoes&tag=new&tag=sale&debug") must equalTo({ q: "red shoes", tag: ["new", "sale"], debug: "" })
        },
        "It should keep '=' inside values" in do {
            parseQueryString("token=abc%3D%3D&expr=a=b") must equalTo({ token: "abc==", expr: "a=b" })
        },
        "It should return an empty object for blank input" in do {
            [parseQueryString(""), parseQueryString(null), parseQueryString("?")] must equalTo([{}, {}, {}])
        },
        "It should round-trip with toQueryString" in do {
            parseQueryString(toQueryString({ q: "a b&c", n: 1 })) must equalTo({ q: "a b&c", n: "1" })
        }
    ]
]
