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
    }
]