%dw 2.0
import repeat from dw::core::Strings

/**
* Masks the last N characters of a string while keeping the leading characters visible.
*
* * @param value The input string to mask.
* * @param mask Number of characters to mask at the end. Defaults to `4`.
* * @param maskChar Character used for masking. Defaults to `"*"`.
* * @return A string with the beginning visible and the remaining characters masked.
*
* === Example
*
* This example shows how to mask the last 4 characters and keep the leading characters visible.
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import maskLast from utilities::Mask
* ---
* maskLast("1234567890")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "123456****"
* ----
**/
fun maskLast(value: String, mask: Number = 4, maskChar: String = "*") =
    if (isEmpty(value) or sizeOf(value) <= mask)
        value
    else
        value[0 to (sizeOf(value) - 1) - mask] ++ (maskChar repeat mask)

/**
* Masks the first portion of a string with mask characters while keeping the trailing characters visible.
*
* * @param value The input string to mask.
* * @param mask Number of characters to mask at the beginning. Defaults to `4`.
* * @param maskChar Character used for masking. Defaults to `"*"`.
* * @return A string with the first N characters masked and the remaining characters visible.
*
* === Example
*
* This example shows how to replace the first 4 characters of a string with mask characters.
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import maskFirst from utilities::Mask
* ---
* maskFirst("1234567890")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "****567890"
* ----
**/
fun maskFirst(value: String, mask: Number = 4, maskChar: String = "*") =
    if (isEmpty(value) or sizeOf(value) <= mask)
        value
    else
        (maskChar repeat mask) ++ value[mask to -1]

/**
* Masks the middle portion of a string while keeping characters at both ends visible.
*
* * @param value The input string to mask.
* * @param firstVisible Number of characters to keep visible at the beginning. Defaults to `2`.
* * @param lastVisible Number of characters to keep visible at the end. Defaults to `2`.
* * @param maskChar Character used for masking. Defaults to `"*"`.
* * @return A string with only the middle characters masked.
*
* === Example
*
* This example shows how to mask the middle portion of a string while preserving 2 characters at each end.
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import maskMid from utilities::Mask
* ---
* maskMid("1234567890")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "12******90"
* ----
**/
fun maskMid(
            value: String,
            firstVisible: Number = 2,
            lastVisible: Number = 2,
            maskChar: String = "*"
) =
    if (isEmpty(value) or sizeOf(value) <= (firstVisible + lastVisible))
        value
    else
        value[0 to firstVisible - 1] ++
                (maskChar repeat (sizeOf(value) - firstVisible - lastVisible)) ++
                value[-lastVisible to -1]

/**
* Masks a custom range within a string starting at a specific index.
*
* * @param value The input string to mask.
* * @param start Zero-based starting index for the mask.
* * @param length Number of characters to mask from the start index.
* * @param maskChar Character used for masking. Defaults to `"*"`.
* * @return A string with the specified range masked.
*
* === Example
*
* This example shows how to mask 4 characters starting from index 2.
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import maskCustom from utilities::Mask
* ---
* maskCustom("1234567890", 2, 4)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "12****7890"
* ----
**/
fun maskCustom(
               value: String,
               start: Number,
               length: Number,
               maskChar: String = "*"
) =
    if (isEmpty(value))
        value
    else do {
        var end = min([ start + length, sizeOf(value) ]) default sizeOf(value)
        var prefix = if (start > 0) value[0 to start - 1] else ""
        var suffix = if (end < sizeOf(value)) value[end to -1] else ""
        ---
        prefix ++ (maskChar repeat (end - start)) ++ suffix
    }

/**
* Recursively traverses a JSON structure (Objects, Arrays, or primitive values) and applies 
* middle-masking (`maskMid`) to sensitive field values matching the specified key names.
*
* Key matching against `sensitiveKeys` is case-insensitive.
* String and Number values belonging to matching sensitive keys are masked by preserving a specified 
* number of leading and trailing characters while replacing middle characters with `maskChar`.
* Boolean values matching sensitive keys return `false`.
*
* * @param data The input structure (Object, Array, or primitive) to traverse and mask.
* * @param sensitiveKeys Array of field names (case-insensitive) to search for and mask.
* * @param firstVisible Number of leading unmasked characters to preserve at the start of the value. Defaults to `2`.
* * @param lastVisible Number of trailing unmasked characters to preserve at the end of the value. Defaults to `2`.
* * @param maskChar Character used to replace middle characters. Defaults to `"*"`.
* * @return A cloned data structure with matching sensitive fields masked.
*
* === Example
*
* This example demonstrates masking sensitive keys across nested objects and arrays while keeping 3 leading and 4 trailing characters visible.
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import maskNestedPayload from utilities::Mask
* output application/json
*
* var sensitiveKeys = ["ssn", "creditCard"]
* var payload = {
*   user: {
*     name: "John Doe",
*     ssn: "123-45-6789",
*     cards: [
*       { creditCard: "4111222233334444" }
*     ]
*   }
* }
* ---
* maskNestedPayload(payload, sensitiveKeys, 3, 4, "*")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* {
*   "user": {
*     "name": "John Doe",
*     "ssn": "123****6789",
*     "cards": [
*       {
*         "creditCard": "411*********4444"
*       }
*     ]
*   }
* }
* ----
**/
fun maskNestedPayload(
  data: Any,
  sensitiveKeys: Array<String>,
  firstVisible: Number = 2,
  lastVisible: Number = 2,
  maskChar: String = "*"
): Any =
  data match {
    case is Object -> data mapObject (value, key) -> do {
      var keyName = lower(key as String)
      var lowerSensitiveKeys = sensitiveKeys map lower($)
      ---
      (key): if (lowerSensitiveKeys contains keyName)
               value match {
                 case v is String -> maskMid(v, firstVisible, lastVisible, maskChar)
                 case v is Number -> maskMid(v as String, firstVisible, lastVisible, maskChar)
                 case v is Boolean -> false
                 else -> value
               }
             else 
               maskNestedPayload(value, sensitiveKeys, firstVisible, lastVisible, maskChar)
    }
    case is Array -> data map (item) -> maskNestedPayload(item, sensitiveKeys, firstVisible, lastVisible, maskChar)
    else -> data
  }