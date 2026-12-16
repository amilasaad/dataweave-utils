%dw 2.0
import * from dw::test::Tests
import * from dw::test::Asserts
import * from dw::core::Arrays

import * from utilities::Validation
    
var validEmails = [
    "user@example.com",
    "john.doe@gmail.com",
    "test.user+dev@company.co.uk"
]

var invalidEmails = [
    "user",
    "user@",
    "@example.com",
    "user@example",
    "user example@test.com"
]

var validUUIDs = [
    "550e8400-e29b-41d4-a716-446655440000",
    "6ba7b810-9dad-11d1-80b4-00c04fd430c8",
    "f47ac10b-58cc-4372-a567-0e02b2c3d479"
]

var invalidUUIDs = [
    "12345",
    "550e8400-e29b-41d4-a716",
    "550e8400-e29b-61d4-a716-446655440000",
    "not-a-uuid"
]

---
"Validation Module Tests" describedBy [
    "isEmail - valid emails" in do {
        (validEmails every ((email) -> isEmail(email))) must true
    },

    "isEmail - invalid emails" in do {
        (invalidEmails every ((email) -> not isEmail(email))) must true
    },

    "isUUID - valid UUIDs" in do {
        (validUUIDs every ((uuid) -> isUUID(uuid))) must true
    },

    "isUUID - invalid UUIDs" in do {
        (invalidUUIDs every ((uuid) -> not isUUID(uuid))) must true
    },

    "isURL" in do {
        [
            "https://api.example.com/v1/orders?id=7",
            "http://localhost:8081/api",
            "https://example.com",
            "ftp://example.com",
            "example.com",
            "https://exa mple.com"
        ] map isURL($) must equalTo([true, true, true, false, false, false])
    },

    "isIPv4" in do {
        ["192.168.1.10", "0.0.0.0", "255.255.255.255", "256.1.1.1", "1.2.3", "01.2.3.4"] map isIPv4($)
            must equalTo([true, true, true, false, false, false])
    },

    "isPhoneE164" in do {
        ["+639171234567", "+14155552671", "09171234567", "+0123456789", "+63 917 123 4567"] map isPhoneE164($)
            must equalTo([true, true, false, false, false])
    },

    "isCreditCard" in do {
        ["4111 1111 1111 1111", "5555-5555-5555-4444", "378282246310005", "4111 1111 1111 1112", "1234", "4111a11111111111"] map isCreditCard($)
            must equalTo([true, true, true, false, false, false])
    },

    "isValidDate" in do {
        [
            isValidDate("2024-02-29"),
            isValidDate("2023-02-29"),
            isValidDate("2024-02-30"),
            isValidDate("2024-13-01"),
            isValidDate("15/08/2024", "dd/MM/yyyy"),
            isValidDate("2024-8-15"),
            isValidDate("not a date")
        ] must equalTo([true, false, false, false, true, false, false])
    },

    "isJson" in do {
        [isJson("{\"id\": 1}"), isJson("[1, 2]"), isJson("{id: 1"), isJson(""), isJson("   ")]
            must equalTo([true, true, false, false, false])
    },

    "missingFields" in do {
        missingFields({ id: 1, name: " ", email: null, active: false }, ["id", "name", "email", "phone", "active"])
            must equalTo(["name", "email", "phone"])
    },

    "hasRequiredFields" in do {
        [
            hasRequiredFields({ id: 1, name: "Ana" }, ["id", "name"]),
            hasRequiredFields({ id: 1 }, ["id", "name"])
        ] must equalTo([true, false])
    }
]