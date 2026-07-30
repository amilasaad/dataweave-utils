%dw 2.0

/**
* Validates whether a string matches a valid email address format.
*
* The validation checks for:
* - A valid local part containing supported email characters.
* - A domain name separated by `@`.
* - A top-level domain containing at least two alphabetic characters.
*
* * @param value The input string to validate as an email address.
* * @return `true` if the value matches a valid email format, otherwise `false`.
*
* === Example
*
* This example validates a valid email address.
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isEmail from dw::Validation
* ---
* isEmail("developer@example.com")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* true
* ----
**/
fun isEmail(value: String) =
    value matches /^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/

/**
* Validates whether a string is a valid UUID (Universally Unique Identifier).
*
* The validation supports RFC 4122 UUID formats:
* - Standard 8-4-4-4-12 hexadecimal format.
* - UUID versions 1 through 5.
* - Valid UUID variant values.
*
* * @param value The input string to validate as a UUID.
* * @return `true` if the value matches a valid UUID format, otherwise `false`.
*
* === Example
*
* This example validates a UUID version 4 value.
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isUUID from dw::Validation
* ---
* isUUID("550e8400-e29b-41d4-a716-446655440000")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* true
* ----
**/
fun isUUID(value: String) =
    value matches /^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$/