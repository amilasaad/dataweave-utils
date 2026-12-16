%dw 2.0
import try from dw::Runtime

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
* import isEmail from utilities::Validation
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
* import isUUID from utilities::Validation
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

/**
* Validates whether a string is an absolute HTTP or HTTPS URL.
*
* * @param value The input string to validate.
* * @return `true` if the value is an `http://` or `https://` URL with a host, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isURL from utilities::Validation
* ---
* [isURL("https://api.example.com/v1/orders?id=7"), isURL("ftp://example.com")]
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [true, false]
* ----
**/
fun isURL(value: String): Boolean =
    value matches /^https?:\/\/[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*(:\d{1,5})?([\/?#][^\s]*)?$/

/**
* Validates whether a string is an IPv4 address with every octet between 0 and 255.
*
* * @param value The input string to validate.
* * @return `true` if the value is a valid IPv4 address, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isIPv4 from utilities::Validation
* ---
* [isIPv4("192.168.1.10"), isIPv4("256.1.1.1")]
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [true, false]
* ----
**/
fun isIPv4(value: String): Boolean =
    value matches /^((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.){3}(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)$/

/**
* Validates whether a string is a phone number in international E.164 format:
* a `+`, a country code that does not start with `0`, and 7 to 15 digits in total, with no spaces.
*
* * @param value The input string to validate.
* * @return `true` if the value is in E.164 format, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isPhoneE164 from utilities::Validation
* ---
* [isPhoneE164("+639171234567"), isPhoneE164("09171234567")]
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [true, false]
* ----
**/
fun isPhoneE164(value: String): Boolean =
    value matches /^\+[1-9]\d{6,14}$/

/**
* Validates a payment card number using its length (13 to 19 digits) and the Luhn checksum.
* Spaces and hyphens are ignored.
*
* * @param value The card number to validate.
* * @return `true` if the number passes the Luhn check, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isCreditCard from utilities::Validation
* ---
* [isCreditCard("4111 1111 1111 1111"), isCreditCard("4111 1111 1111 1112")]
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [true, false]
* ----
**/
fun isCreditCard(value: String): Boolean = do {
    var digits = value replace /[\s-]/ with ""
    ---
    if (not (digits matches /^\d{13,19}$/)) false
    else do {
        var reversedDigits = (0 to sizeOf(digits) - 1) map ((index) -> digits[sizeOf(digits) - 1 - index] as Number)
        var total = sum(reversedDigits map ((digit, index) ->
            if (isOdd(index)) (if (digit * 2 > 9) digit * 2 - 9 else digit * 2)
            else digit
        ))
        ---
        mod(total, 10) == 0
    }
}

/**
* Validates whether a string is a real calendar date in the given format.
* Unlike a plain `as Date` coercion, impossible dates such as `2024-02-30` are rejected.
*
* * @param value The input string to validate.
* * @param format The expected date pattern. Defaults to `"yyyy-MM-dd"`.
* * @return `true` if the value is a valid date in that format, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isValidDate from utilities::Validation
* ---
* [isValidDate("2024-02-29"), isValidDate("2024-02-30"), isValidDate("15/08/2024", "dd/MM/yyyy")]
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [true, false, true]
* ----
**/
fun isValidDate(value: String, format: String = "yyyy-MM-dd"): Boolean = do {
    var parsed = try(() -> value as Date {format: format})
    ---
    if (parsed.success) ((parsed.result as Date) as String {format: format}) == value
    else false
}

/**
* Validates whether a string is well-formed JSON.
*
* * @param value The input string to validate.
* * @return `true` if the value can be parsed as JSON, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isJson from utilities::Validation
* ---
* [isJson("{\"id\": 1}"), isJson("{id: 1")]
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [true, false]
* ----
**/
fun isJson(value: String): Boolean =
    if (isBlank(value)) false
    else try(() -> read(value, "application/json")).success

/**
* Lists the required fields that are missing from an object. A field counts as missing when it is absent,
* `null`, or a blank string.
*
* * @param data The object to check.
* * @param requiredFields The names of the fields that must be present.
* * @return The names of the missing fields, in the order given. An empty array means all fields are present.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import missingFields from utilities::Validation
* ---
* missingFields({ id: 1, name: " ", email: null }, ["id", "name", "email", "phone"])
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* ["name", "email", "phone"]
* ----
**/
fun missingFields(data: Object, requiredFields: Array<String>): Array<String> =
    requiredFields filter ((field) ->
        data[field] match {
            case is Null -> true
            case text is String -> isBlank(text)
            else -> false
        }
    )

/**
* Checks whether an object has all required fields. A field counts as missing when it is absent,
* `null`, or a blank string. Use `missingFields` to find out which ones are missing.
*
* * @param data The object to check.
* * @param requiredFields The names of the fields that must be present.
* * @return `true` if every required field is present, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import hasRequiredFields from utilities::Validation
* ---
* hasRequiredFields({ id: 1, name: "Ana" }, ["id", "name"])
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* true
* ----
**/
fun hasRequiredFields(data: Object, requiredFields: Array<String>): Boolean =
    isEmpty(missingFields(data, requiredFields))
