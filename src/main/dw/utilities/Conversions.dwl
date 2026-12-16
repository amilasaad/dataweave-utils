%dw 2.0
import try from dw::Runtime
import drop from dw::core::Arrays
import ensureArray from utilities::Arrays
import encodeURIComponent, decodeURIComponent from dw::core::URL

/**
* Converts common boolean representations to a Boolean.
*
* Recognized values (case-insensitive, surrounding spaces ignored):
* - `true`, `"true"`, `"yes"`, `"y"`, `"1"`, `"on"` and any non-zero number are `true`.
* - `false`, `"false"`, `"no"`, `"n"`, `"0"`, `"off"` and `0` are `false`.
*
* * @param value The value to convert.
* * @param defaultValue The value returned for anything not recognized, including `null`. Defaults to `false`.
* * @return The Boolean value.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import parseBoolean from utilities::Conversions
* ---
* [parseBoolean("Yes"), parseBoolean("0"), parseBoolean("maybe", true)]
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [true, false, true]
* ----
**/
fun parseBoolean(value: Any, defaultValue: Boolean = false): Boolean =
    value match {
        case flag is Boolean -> flag
        case number is Number -> number != 0
        case text is String -> do {
            var normalized = lower(trim(text))
            ---
            if (["true", "yes", "y", "1", "on"] contains normalized) true
            else if (["false", "no", "n", "0", "off"] contains normalized) false
            else defaultValue
        }
        else -> defaultValue
    }

/**
* Parses a JSON string, returning a fallback instead of failing when the text is blank or not valid JSON.
*
* * @param text The JSON text.
* * @param defaultValue The value returned when the text cannot be parsed. Defaults to `null`.
* * @return The parsed value, or `defaultValue`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import parseJsonOrDefault from utilities::Conversions
* output application/json
* ---
* [parseJsonOrDefault("{\"id\": 1}"), parseJsonOrDefault("not json", {})]
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [{ "id": 1 }, {}]
* ----
**/
fun parseJsonOrDefault(text: String | Null, defaultValue: Any = null): Any =
    if (isBlank(text)) defaultValue
    else do {
        var parsed = try(() -> read(text as String, "application/json"))
        ---
        if (parsed.success) parsed.result else defaultValue
    }

/**
* Serializes a value to a JSON string, for example to store it in a single field or log it.
*
* * @param data The value to serialize.
* * @param pretty Whether to indent the output. Defaults to `false`: a single line, with DataWeave's
* standard space after each `:`.
* * @return The JSON text.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import toJsonString from utilities::Conversions
* ---
* toJsonString({ id: 1, tags: ["a", "b"] })
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "{\"id\": 1,\"tags\": [\"a\",\"b\"]}"
* ----
**/
fun toJsonString(data: Any, pretty: Boolean = false): String =
    write(data, "application/json", { indent: pretty }) as String

/**
* Builds a URL query string from an object. Values are URL-encoded, `null` values are skipped
* and array values repeat the parameter.
*
* * @param params The query parameters.
* * @return The query string without a leading `?`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import toQueryString from utilities::Conversions
* ---
* toQueryString({ q: "red shoes", page: 2, size: null, tag: ["new", "sale"] })
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "q=red%20shoes&page=2&tag=new&tag=sale"
* ----
**/
fun toQueryString(params: Object): String =
    entriesOf(params) flatMap ((entry): Array<String> ->
        (ensureArray(entry.value) filter ((item) -> item != null)) map ((item): String ->
            encodeURIComponent(entry.key as String) ++ "=" ++ encodeURIComponent(item as String)
        )
    ) joinBy "&"

/**
* Parses a URL query string into an object. Values are URL-decoded (`+` is read as a space)
* and repeated parameters become arrays.
*
* * @param query The query string, with or without a leading `?`.
* * @return An object of parameter names and values. Parameters without `=` get an empty string.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import parseQueryString from utilities::Conversions
* output application/json
* ---
* parseQueryString("?q=red+shoes&tag=new&tag=sale&debug")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* { "q": "red shoes", "tag": ["new", "sale"], "debug": "" }
* ----
**/
fun parseQueryString(query: String | Null): Object =
    if (isBlank(query)) {}
    else do {
        fun decode(text: String): String = decodeURIComponent(text replace /\+/ with " ")
        var pairs = ((query as String) replace /^\?/ with "") splitBy "&"
            filter ((pair) -> not isEmpty(pair))
            map ((pair) -> do {
                var parts = pair splitBy "="
                ---
                {
                    key: decode(parts[0]),
                    value: if (sizeOf(parts) > 1) decode((parts drop 1) joinBy "=") else ""
                }
            })
        ---
        pairs groupBy ((pair) -> pair.key) mapObject ((group, key) -> {
            (key): if (sizeOf(group) == 1) group[0].value else group.value
        })
    }
