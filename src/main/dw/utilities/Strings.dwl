%dw 2.0
import drop from dw::core::Arrays

/**
* Checks whether a string contains at least one non-whitespace character.
*
* This is the inverse of the core `isBlank` function and is handy inside `filter` and conditional expressions.
*
* * @param value The string to check. `null` is treated as blank.
* * @return `true` if the value is not `null`, not empty and not only whitespace, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isNotBlank from utilities::Strings
* ---
* [isNotBlank("Mule"), isNotBlank("   "), isNotBlank(null)]
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [true, false, false]
* ----
**/
fun isNotBlank(value: String | Null): Boolean = not isBlank(value)

/**
* Returns a fallback value when a string is `null`, empty or only whitespace.
*
* Unlike the `default` operator, this also replaces empty and whitespace-only strings.
*
* * @param value The string to check.
* * @param defaultValue The value returned when `value` is blank.
* * @return `value` when it is not blank, otherwise `defaultValue`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import defaultIfBlank from utilities::Strings
* ---
* defaultIfBlank("   ", "N/A")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "N/A"
* ----
**/
fun defaultIfBlank(value: String | Null, defaultValue: String): String =
    if (isBlank(value)) defaultValue else value as String

/**
* Splits a string into words, detecting camelCase, PascalCase, snake_case, kebab-case,
* spaces and other separators. Consecutive capitals are treated as an acronym (`XMLHttp` becomes `XML`, `Http`).
*
* This function is the basis of the case-conversion functions in this module.
*
* * @param value The string to split.
* * @return An array of words with all separators removed. Returns `[]` for blank input.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import splitWords from utilities::Strings
* ---
* splitWords("customerID_value-XMLHttpRequest")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* ["customer", "ID", "value", "XML", "Http", "Request"]
* ----
**/
fun splitWords(value: String | Null): Array<String> =
    if (isBlank(value)) []
    else do {
        var acronymsSplit = (value as String) replace /([A-Z]+)([A-Z][a-z])/ with ($[1] ++ " " ++ $[2])
        var camelSplit = acronymsSplit replace /([a-z0-9])([A-Z])/ with ($[1] ++ " " ++ $[2])
        var cleaned = trim(camelSplit replace /[^A-Za-z0-9]+/ with " ")
        ---
        if (isEmpty(cleaned)) [] else cleaned splitBy /\s+/
    }

/**
* Upper-cases the first character of a string and leaves the rest unchanged.
*
* * @param value The string to capitalize.
* * @return The string with its first character in upper case. `null` returns `null`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import capitalizeFirst from utilities::Strings
* ---
* capitalizeFirst("dataWeave")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "DataWeave"
* ----
**/
fun capitalizeFirst(value: String): String =
    if (isEmpty(value)) value
    else upper(value[0]) ++ (value[1 to -1] default "")

fun capitalizeFirst(value: Null): Null = null

/**
* Converts a string to camelCase.
*
* * @param value The string to convert. Any mix of spaces, `_`, `-` and case changes is accepted.
* * @return The camelCase string. `null` returns `null`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import toCamelCase from utilities::Strings
* ---
* toCamelCase("first_name")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "firstName"
* ----
**/
fun toCamelCase(value: String): String = do {
    var parts = splitWords(value)
    ---
    if (isEmpty(parts)) ""
    else lower(parts[0]) ++ ((parts drop 1) map capitalizeFirst(lower($)) joinBy "")
}

fun toCamelCase(value: Null): Null = null

/**
* Converts a string to PascalCase.
*
* * @param value The string to convert.
* * @return The PascalCase string. `null` returns `null`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import toPascalCase from utilities::Strings
* ---
* toPascalCase("order-line-item")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "OrderLineItem"
* ----
**/
fun toPascalCase(value: String): String =
    splitWords(value) map capitalizeFirst(lower($)) joinBy ""

fun toPascalCase(value: Null): Null = null

/**
* Converts a string to snake_case.
*
* * @param value The string to convert.
* * @return The snake_case string. `null` returns `null`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import toSnakeCase from utilities::Strings
* ---
* toSnakeCase("firstName")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "first_name"
* ----
**/
fun toSnakeCase(value: String): String =
    splitWords(value) map lower($) joinBy "_"

fun toSnakeCase(value: Null): Null = null

/**
* Converts a string to kebab-case.
*
* * @param value The string to convert.
* * @return The kebab-case string. `null` returns `null`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import toKebabCase from utilities::Strings
* ---
* toKebabCase("OrderLineItem")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "order-line-item"
* ----
**/
fun toKebabCase(value: String): String =
    splitWords(value) map lower($) joinBy "-"

fun toKebabCase(value: Null): Null = null

/**
* Converts a string to CONSTANT_CASE (upper snake case), as used for constants and environment variables.
*
* * @param value The string to convert.
* * @return The CONSTANT_CASE string. `null` returns `null`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import toConstantCase from utilities::Strings
* ---
* toConstantCase("maxRetryCount")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "MAX_RETRY_COUNT"
* ----
**/
fun toConstantCase(value: String): String =
    splitWords(value) map upper($) joinBy "_"

fun toConstantCase(value: Null): Null = null

/**
* Converts a string to Title Case: the first letter of every whitespace-separated word is upper case
* and the rest are lower case. Punctuation is kept, and repeated whitespace becomes a single space.
*
* * @param value The string to convert.
* * @return The Title Case string. `null` returns `null`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import toTitleCase from utilities::Strings
* ---
* toTitleCase("hello   WORLD, from mule")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "Hello World, From Mule"
* ----
**/
fun toTitleCase(value: String): String =
    if (isBlank(value)) ""
    else (trim(value) splitBy /\s+/) map capitalizeFirst(lower($)) joinBy " "

fun toTitleCase(value: Null): Null = null

/**
* Shortens a string to a maximum length, appending a suffix when it is cut.
* The suffix counts towards the maximum length.
*
* * @param value The string to truncate.
* * @param maxLength The maximum length of the result, suffix included.
* * @param suffix The text appended when the string is cut. Defaults to `"..."`.
* * @return The original string if it fits, otherwise the shortened string ending with `suffix`. `null` returns `null`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import truncate from utilities::Strings
* ---
* truncate("The quick brown fox", 10)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "The qui..."
* ----
**/
fun truncate(value: String, maxLength: Number, suffix: String = "..."): String =
    if (sizeOf(value) <= maxLength) value
    else if (maxLength <= 0) ""
    else if (maxLength <= sizeOf(suffix)) suffix[0 to maxLength - 1]
    else value[0 to maxLength - sizeOf(suffix) - 1] ++ suffix

fun truncate(value: Null, maxLength: Number, suffix: String = "..."): Null = null

/**
* Trims a string and collapses every run of whitespace (spaces, tabs, line breaks) into a single space.
*
* * @param value The string to normalize.
* * @return The normalized string. `null` returns `null`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import normalizeWhitespace from utilities::Strings
* ---
* normalizeWhitespace("  123   Main \n Street ")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "123 Main Street"
* ----
**/
fun normalizeWhitespace(value: String): String =
    trim(value replace /\s+/ with " ")

fun normalizeWhitespace(value: Null): Null = null

/**
* Removes every character that is not a letter, digit or whitespace.
*
* * @param value The string to clean.
* * @return The string without special characters. `null` returns `null`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import removeSpecialChars from utilities::Strings
* ---
* removeSpecialChars("Order #123 (urgent)!")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "Order 123 urgent"
* ----
**/
fun removeSpecialChars(value: String): String =
    value replace /[^A-Za-z0-9\s]/ with ""

fun removeSpecialChars(value: Null): Null = null

/**
* Converts a string to a URL-friendly slug: lower case letters and digits separated by single hyphens.
*
* * @param value The string to convert.
* * @return The slug. `null` returns `null`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import slugify from utilities::Strings
* ---
* slugify("  Hello World: DataWeave 2.0! ")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "hello-world-dataweave-2-0"
* ----
**/
fun slugify(value: String): String =
    (lower(value) replace /[^a-z0-9]+/ with "-") replace /^-+|-+$/ with ""

fun slugify(value: Null): Null = null

/**
* Removes HTML and XML tags from a string and trims the result. Tag contents are kept.
*
* This is meant for cleaning display text, not for sanitizing untrusted HTML.
*
* * @param value The string containing markup.
* * @return The text without tags. `null` returns `null`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import stripHtml from utilities::Strings
* ---
* stripHtml("<p>Hello <b>World</b></p>")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "Hello World"
* ----
**/
fun stripHtml(value: String): String =
    trim(value replace /<[^>]*>/ with "")

fun stripHtml(value: Null): Null = null

/**
* Builds upper-case initials from the words of a string.
*
* * @param value The string, typically a person's or company's name.
* * @return The initials. `null` returns `null`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import initials from utilities::Strings
* ---
* initials("john ronald tolkien")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "JRT"
* ----
**/
fun initials(value: String): String =
    splitWords(value) map upper($[0]) joinBy ""

fun initials(value: Null): Null = null

/**
* Compares two strings, ignoring case.
*
* * @param left The first string.
* * @param right The second string.
* * @return `true` if both strings are equal ignoring case, or both are `null`, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import equalsIgnoreCase from utilities::Strings
* ---
* equalsIgnoreCase("ACTIVE", "active")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* true
* ----
**/
fun equalsIgnoreCase(left: String | Null, right: String | Null): Boolean =
    lower(left) == lower(right)

/**
* Checks whether a string contains another string, ignoring case.
*
* * @param value The string to search in.
* * @param search The string to look for.
* * @return `true` if `value` contains `search` ignoring case, otherwise `false`. `false` when `value` is `null`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import containsIgnoreCase from utilities::Strings
* ---
* containsIgnoreCase("Payment FAILED: timeout", "failed")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* true
* ----
**/
fun containsIgnoreCase(value: String, search: String): Boolean =
    lower(value) contains lower(search)

fun containsIgnoreCase(value: Null, search: String): Boolean = false

/**
* Splits a delimited string, trims every item and drops empty items.
* The separator is matched literally, not as a regular expression.
*
* * @param value The delimited string.
* * @param separator The separator. Defaults to `","`.
* * @return An array of trimmed, non-empty items. `null` returns `[]`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import splitAndTrim from utilities::Strings
* ---
* splitAndTrim(" red, green ,, blue ")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* ["red", "green", "blue"]
* ----
**/
fun splitAndTrim(value: String, separator: String = ","): Array<String> =
    (value splitBy separator) map trim($) filter ((item) -> not isEmpty(item))

fun splitAndTrim(value: Null, separator: String = ","): Array<String> = []
