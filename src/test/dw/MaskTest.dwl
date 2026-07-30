%dw 2.0
import * from dw::test::Tests
import * from dw::test::Asserts

import * from utilities::Mask
---
"MaskUtils" describedBy [

    "maskLast" describedBy [
        "It should keep the first N characters visible and replace the last 4 characters with mask characters" in do {
            maskLast("1234567890") must equalTo("123456****")
        },
        "It should keep custom prefix length visible and mask the last N characters" in do {
            maskLast("1234567890", 2) must equalTo("12345678**")
        },
        "It should support a custom mask character" in do {
            maskLast("1234567890", 4, "#") must equalTo("123456####")
        },
        "It should return original value if string length is <= visible parameter" in do {
            maskLast("1234", 4) must equalTo("1234")
        },
        "It should return empty string when input is empty" in do {
            maskLast("") must equalTo("")
        }
    ],

    "maskFirst" describedBy [
        "It should mask the first 4 characters and keep remaining characters visible" in do {
            maskFirst("1234567890") must equalTo("****567890")
        },
        "It should mask custom number of characters at the start" in do {
            maskFirst("1234567890", 2) must equalTo("**34567890")
        },
        "It should support a custom mask character" in do {
            maskFirst("1234567890", 4, "#") must equalTo("####567890")
        },
        "It should return original value if string length is <= visible parameter" in do {
            maskFirst("123", 3) must equalTo("123")
        },
        "It should return empty string when input is empty" in do {
            maskFirst("") must equalTo("")
        }
    ],

    "maskMid" describedBy [
        "It should mask middle characters using default parameters (first 2, last 2)" in do {
            maskMid("1234567890") must equalTo("12******90")
        },
        "It should mask middle characters using custom visible limits" in do {
            maskMid("1234567890", 1, 1) must equalTo("1********0")
        },
        "It should support a custom mask character" in do {
            maskMid("1234567890", 2, 2, "X") must equalTo("12XXXXXX90")
        },
        "It should return original value if total visible length exceeds string length" in do {
            maskMid("1234", 2, 2) must equalTo("1234")
        },
        "It should return empty string when input is empty" in do {
            maskMid("") must equalTo("")
        }
    ],

    "maskCustom" describedBy [
        "It should mask a specific range based on start index and length" in do {
            maskCustom("1234567890", 2, 5) must equalTo("12*****890")
        },
        "It should support a custom mask character" in do {
            maskCustom("1234567890", 2, 4, "-") must equalTo("12----7890")
        },
        "It should handle start positions near the beginning" in do {
            maskCustom("1234567890", 0, 3) must equalTo("***4567890")
        },
        "It should cap the mask at string end if length exceeds bounds" in do {
            maskCustom("1234567890", 7, 10) must equalTo("1234567***")
        },
        "It should return empty string when input is empty" in do {
            maskCustom("", 2, 4) must equalTo("")
        }
    ],

    "maskNestedPayload" describedBy [
        "It should recursively mask nested JSON objects and arrays matching sensitive keys" in do {
            var sensitiveKeys = ["ssn", "creditCard"]
            var payload = {
                user: {
                    name: "Jane Doe",
                    ssn: "123-45-6789",
                    accounts: [
                        { creditCard: "4111222233334444" }
                    ]
                }
            }
            var expected = {
                user: {
                    name: "Jane Doe",
                    ssn: "123****6789",
                    accounts: [
                        { creditCard: "411*********4444" }
                    ]
                }
            }
            ---
            maskNestedPayload(payload, sensitiveKeys, 3, 4, "*") must equalTo(expected)
        },
        "It should match sensitive keys regardless of key casing" in do {
            var sensitiveKeys = ["password", "accountnumber"]
            var payload = {
                PASSWORD: "SuperSecretPassword1",
                AccountNumber: "9876543210"
            }
            var expected = {
                PASSWORD: "Su****************d1",
                AccountNumber: "98******10"
            }
            ---
            maskNestedPayload(payload, sensitiveKeys) must equalTo(expected)
        },
        "It should convert numbers to strings before masking and convert booleans to false" in do {
            var sensitiveKeys = ["pin", "isverified"]
            var payload = {
                pin: 987654321,
                isVerified: true
            }
            var expected = {
                pin: "98*****21",
                isVerified: false
            }
            ---
            maskNestedPayload(payload, sensitiveKeys) must equalTo(expected)
        }
    ]

]