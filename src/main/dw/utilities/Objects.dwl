%dw 2.0
import drop from dw::core::Arrays
import toCamelCase, toSnakeCase from utilities::Strings

/**
* Recursively removes fields whose value is `null` from objects, and `null` items from arrays.
*
* * @param data The structure to clean (Object, Array or any other value).
* * @return The structure without `null` values. Other values are returned unchanged.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import removeNullValues from utilities::Objects
* output application/json
* ---
* removeNullValues({ name: "Ana", phone: null, tags: ["a", null], address: { line2: null, city: "Manila" } })
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* { "name": "Ana", "tags": ["a"], "address": { "city": "Manila" } }
* ----
**/
fun removeNullValues(data: Any): Any =
    data match {
        case is Object ->
            data mapObject ((value, key) ->
                if (value == null) {}
                else { (key): removeNullValues(value) }
            )
        case is Array ->
            data map ((item) -> removeNullValues(item)) filter ($ != null)
        else -> data
    }

/**
* Recursively removes empty values: `null`, `""`, `[]` and `{}`. Fields and items that become empty
* after cleaning are removed too.
*
* * @param data The structure to clean (Object, Array or any other value).
* * @return The structure without empty values.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import removeEmptyValues from utilities::Objects
* output application/json
* ---
* removeEmptyValues({ name: "Ana", note: "", tags: [], address: { line2: null } })
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* { "name": "Ana" }
* ----
**/
fun removeEmptyValues(data: Any): Any =
    data match {
        case is Object -> do {
            var cleanedObj = data mapObject ((value, key) -> {
                (key): removeEmptyValues(value)
            })
            ---
            cleanedObj filterObject ((value, key) -> not isEmpty(value))
        }
        case is Array -> do {
            var cleanedArr = data map ((item) -> removeEmptyValues(item))
            ---
            cleanedArr filter ((item) -> not isEmpty(item))
        }
        else -> data
    }

/**
* Keeps only the listed fields of an object.
*
* * @param data The source object.
* * @param fields The names of the fields to keep.
* * @return A new object containing only the listed fields, in their original order.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import pick from utilities::Objects
* output application/json
* ---
* pick({ id: 1, name: "Ana", password: "secret" }, ["id", "name"])
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* { "id": 1, "name": "Ana" }
* ----
**/
fun pick(data: Object, fields: Array<String>): Object =
    data filterObject ((value, key) -> fields contains (key as String))

/**
* Removes the listed fields from an object.
*
* * @param data The source object.
* * @param fields The names of the fields to remove.
* * @return A new object without the listed fields.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import omit from utilities::Objects
* output application/json
* ---
* omit({ id: 1, name: "Ana", password: "secret" }, ["password"])
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* { "id": 1, "name": "Ana" }
* ----
**/
fun omit(data: Object, fields: Array<String>): Object =
    data filterObject ((value, key) -> not (fields contains (key as String)))

/**
* Renames top-level fields of an object using a mapping of old names to new names.
* Fields not in the mapping keep their name, and field order is preserved.
*
* * @param data The source object.
* * @param mapping An object whose keys are current field names and whose values are the new names.
* * @return A new object with the fields renamed.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import renameKeys from utilities::Objects
* output application/json
* ---
* renameKeys({ cust_id: 7, cust_nm: "Ana", active: true }, { cust_id: "customerId", cust_nm: "customerName" })
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* { "customerId": 7, "customerName": "Ana", "active": true }
* ----
**/
fun renameKeys(data: Object, mapping: Object): Object =
    data mapObject ((value, key) -> {
        ((mapping[key as String] default key) as String): value
    })

/**
* Recursively merges two objects. Nested objects are merged field by field; any other value in
* `override`, including arrays and `null`, replaces the value in `base`.
*
* * @param base The object providing default values.
* * @param override The object whose values take precedence.
* * @return A new merged object. Fields of `base` come first, followed by fields only found in `override`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import deepMerge from utilities::Objects
* output application/json
* ---
* deepMerge(
*   { http: { host: "localhost", port: 8081 }, retries: 3 },
*   { http: { port: 443 }, timeout: 30 }
* )
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* { "http": { "host": "localhost", "port": 443 }, "retries": 3, "timeout": 30 }
* ----
**/
fun deepMerge(base: Object, override: Object): Object = do {
    var baseKeys = keysOf(base) map ($ as String)
    var overrideKeys = keysOf(override) map ($ as String)
    ---
    (base mapObject ((value, key) ->
        if (overrideKeys contains (key as String)) do {
            var overrideValue = override[key as String]
            ---
            {
                (key): if ((value is Object) and (overrideValue is Object))
                           deepMerge(value as Object, overrideValue as Object)
                       else overrideValue
            }
        }
        else { (key): value }
    )) ++ (override filterObject ((value, key) -> not (baseKeys contains (key as String))))
}

/**
* Flattens a nested structure into a single-level object whose keys are paths.
* Array items use their zero-based index as the path segment. Empty objects and arrays are kept as values.
*
* * @param data The nested object.
* * @param separator The path separator. Defaults to `"."`.
* * @return A single-level object of path/value pairs.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import flattenObject from utilities::Objects
* output application/json
* ---
* flattenObject({ user: { name: "Ana", roles: ["admin", "dev"] } })
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* { "user.name": "Ana", "user.roles.0": "admin", "user.roles.1": "dev" }
* ----
**/
fun flattenObject(data: Object, separator: String = "."): Object = do {
    fun joinPath(prefix: String, segment: String): String =
        if (isEmpty(prefix)) segment else prefix ++ separator ++ segment

    fun collect(value: Any, prefix: String): Array<Object> =
        value match {
            case o is Object ->
                if (isEmpty(o) and not isEmpty(prefix)) [{ (prefix): o }]
                else entriesOf(o) flatMap ((entry) -> collect(entry.value, joinPath(prefix, entry.key as String)))
            case a is Array ->
                if (isEmpty(a)) [{ (prefix): a }]
                else a flatMap ((item, index) -> collect(item, joinPath(prefix, index as String)))
            else -> [{ (prefix): value }]
        }
    ---
    { (collect(data, "")) }
}

/**
* Reads a value from a nested structure using a path string. Numeric segments index into arrays.
*
* * @param data The structure to read from.
* * @param path The path, for example `"order.items.0.sku"`.
* * @param separator The path separator. Defaults to `"."`.
* * @return The value at the path, or `null` when any segment does not exist.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import getPath from utilities::Objects
* ---
* getPath({ order: { items: [{ sku: "A-1" }, { sku: "B-2" }] } }, "order.items.1.sku")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "B-2"
* ----
**/
fun getPath(data: Any, path: String, separator: String = "."): Any =
    (path splitBy separator) reduce ((segment, current = data) ->
        current match {
            case o is Object -> o[segment]
            case a is Array -> if (segment matches /\d+/) a[segment as Number] else null
            else -> null
        }
    )

/**
* Checks whether a path exists in a nested structure. Unlike `getPath`, this returns `true`
* for a field that exists with a `null` value.
*
* * @param data The structure to check.
* * @param path The path, for example `"order.items.0.sku"`.
* * @param separator The path separator. Defaults to `"."`.
* * @return `true` if every segment of the path exists, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import hasPath from utilities::Objects
* ---
* [hasPath({ a: { b: null } }, "a.b"), hasPath({ a: { b: null } }, "a.c")]
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [true, false]
* ----
**/
fun hasPath(data: Any, path: String, separator: String = "."): Boolean = do {
    fun check(value: Any, segments: Array<String>): Boolean =
        if (isEmpty(segments)) true
        else do {
            var segment = segments[0]
            ---
            value match {
                case o is Object ->
                    if (keysOf(o) map ($ as String) contains segment) check(o[segment], segments drop 1)
                    else false
                case a is Array ->
                    if ((segment matches /\d+/) and (segment as Number) < sizeOf(a)) check(a[segment as Number], segments drop 1)
                    else false
                else -> false
            }
        }
    ---
    check(data, path splitBy separator)
}

/**
* Recursively renames every key in a structure, including keys of objects nested in arrays.
*
* * @param data The structure to transform.
* * @param keyMapper A function that receives a key name and returns the new name.
* * @return The structure with all keys renamed. Values are unchanged.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import mapKeysDeep from utilities::Objects
* output application/json
* ---
* mapKeysDeep({ Id: 1, Lines: [{ Sku: "A" }] }, (key) -> lower(key))
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* { "id": 1, "lines": [{ "sku": "A" }] }
* ----
**/
fun mapKeysDeep(data: Any, keyMapper: (key: String) -> String): Any =
    data match {
        case is Object -> data mapObject ((value, key) -> { (keyMapper(key as String)): mapKeysDeep(value, keyMapper) })
        case is Array -> data map ((item) -> mapKeysDeep(item, keyMapper))
        else -> data
    }

/**
* Recursively converts every key in a structure to camelCase.
*
* * @param data The structure to transform.
* * @return The structure with camelCase keys.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import keysToCamelCase from utilities::Objects
* output application/json
* ---
* keysToCamelCase({ first_name: "Ana", home_address: { postal_code: "1000" } })
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* { "firstName": "Ana", "homeAddress": { "postalCode": "1000" } }
* ----
**/
fun keysToCamelCase(data: Any): Any =
    mapKeysDeep(data, (key) -> toCamelCase(key))

/**
* Recursively converts every key in a structure to snake_case.
*
* * @param data The structure to transform.
* * @return The structure with snake_case keys.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import keysToSnakeCase from utilities::Objects
* output application/json
* ---
* keysToSnakeCase({ firstName: "Ana", homeAddress: { postalCode: "1000" } })
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* { "first_name": "Ana", "home_address": { "postal_code": "1000" } }
* ----
**/
fun keysToSnakeCase(data: Any): Any =
    mapKeysDeep(data, (key) -> toSnakeCase(key))

/**
* Swaps the keys and values of an object. Values are coerced to strings to become keys,
* so this is intended for objects with simple values.
*
* * @param data The object to invert.
* * @return A new object whose keys are the original values and whose values are the original keys.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import invertObject from utilities::Objects
* output application/json
* ---
* invertObject({ A: "Active", I: "Inactive" })
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* { "Active": "A", "Inactive": "I" }
* ----
**/
fun invertObject(data: Object): Object =
    data mapObject ((value, key) -> { (value as String): key as String })
