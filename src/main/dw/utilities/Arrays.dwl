%dw 2.0
import drop, take from dw::core::Arrays

/**
* Wraps a value in an array unless it already is one.
*
* This is especially useful with XML, where a repeated element is read as an array
* only when it occurs more than once.
*
* * @param value Any value.
* * @return `[]` for `null`, the value itself for an array, otherwise `[value]`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import ensureArray from utilities::Arrays
* ---
* [ensureArray(null), ensureArray("a"), ensureArray(["a", "b"])]
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [[], ["a"], ["a", "b"]]
* ----
**/
fun ensureArray(value: Any): Array =
    value match {
        case is Null -> []
        case items is Array -> items
        else -> [value]
    }

/**
* Removes `null` items from an array. Other values, such as `""`, `0`, `false` and `[]`, are kept.
*
* * @param items The array to clean.
* * @return The array without `null` items.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import compact from utilities::Arrays
* ---
* compact([1, null, 0, "", null, false])
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [1, 0, "", false]
* ----
**/
fun compact(items: Array): Array =
    items filter ((item) -> item != null)

/**
* Recursively flattens nested arrays to any depth. The core `flatten` only removes one level.
*
* * @param items The nested array.
* * @return A single-level array with all items in their original order.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import flattenDeep from utilities::Arrays
* ---
* flattenDeep([1, [2, [3, [4]]], 5])
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [1, 2, 3, 4, 5]
* ----
**/
fun flattenDeep(items: Array): Array =
    items flatMap ((item): Array ->
        item match {
            case nested is Array -> flattenDeep(nested)
            else -> [item]
        }
    )

/**
* Builds a lookup object from an array, keyed by the value a selector returns for each item.
* When several items share a key, the first one is kept.
*
* * @param items The array to index.
* * @param keySelector A function that returns the key for an item. The key is coerced to a String.
* * @return An object mapping each key to its item.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import indexBy from utilities::Arrays
* output application/json
* ---
* indexBy([{id: "A1", name: "Pen"}, {id: "B2", name: "Ink"}], (item) -> item.id)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* {
*   "A1": { "id": "A1", "name": "Pen" },
*   "B2": { "id": "B2", "name": "Ink" }
* }
* ----
**/
fun indexBy(items: Array, keySelector: (item: Any) -> Any): Object =
    {
        ((items distinctBy ((item) -> keySelector(item))) map ((item) -> {
            (keySelector(item) as String): item
        }))
    }

/**
* Counts how many times each value occurs in an array. Values are coerced to strings to form the keys,
* so this is intended for arrays of strings, numbers or booleans.
*
* * @param items The array of simple values.
* * @return An object mapping each distinct value to its number of occurrences, in first-seen order.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import frequencies from utilities::Arrays
* output application/json
* ---
* frequencies(["NEW", "PAID", "NEW", "SHIPPED", "NEW"])
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* { "NEW": 3, "PAID": 1, "SHIPPED": 1 }
* ----
**/
fun frequencies(items: Array): Object =
    items groupBy ((item) -> item as String) mapObject ((group, key) -> { (key): sizeOf(group) })

/**
* Returns the distinct values that appear more than once in an array.
*
* * @param items The array to check.
* * @return The duplicated values, each listed once, in first-seen order.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import findDuplicates from utilities::Arrays
* ---
* findDuplicates(["A1", "B2", "A1", "C3", "B2"])
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* ["A1", "B2"]
* ----
**/
fun findDuplicates(items: Array): Array =
    (items filter ((item, index) -> (items indexOf item) != index)) distinctBy $

/**
* Returns the items of the first array that are not in the second array.
*
* * @param left The array to take items from.
* * @param right The items to exclude.
* * @return Items of `left` that do not occur in `right`, in their original order.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import difference from utilities::Arrays
* ---
* difference([1, 2, 3, 4], [2, 4])
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [1, 3]
* ----
**/
fun difference(left: Array, right: Array): Array =
    left filter ((item) -> not (right contains item))

/**
* Returns the distinct items found in both arrays.
*
* * @param left The first array.
* * @param right The second array.
* * @return The distinct items present in both arrays, in the order of `left`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import intersection from utilities::Arrays
* ---
* intersection([1, 2, 2, 3], [2, 3, 4])
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [2, 3]
* ----
**/
fun intersection(left: Array, right: Array): Array =
    (left filter ((item) -> right contains item)) distinctBy $

/**
* Combines two arrays and removes duplicates.
*
* * @param left The first array.
* * @param right The second array.
* * @return The distinct items of both arrays, in first-seen order.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import union from utilities::Arrays
* ---
* union([1, 2, 3], [3, 4, 1])
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [1, 2, 3, 4]
* ----
**/
fun union(left: Array, right: Array): Array =
    (left ++ right) distinctBy $

/**
* Returns one page of an array.
*
* * @param items The full array.
* * @param page The page number, starting at `1`.
* * @param pageSize The number of items per page.
* * @return The items of the requested page. Returns `[]` when the page is out of range or the arguments are less than 1.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import paginate from utilities::Arrays
* ---
* paginate([1, 2, 3, 4, 5, 6, 7], 2, 3)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [4, 5, 6]
* ----
**/
fun paginate(items: Array, page: Number, pageSize: Number): Array =
    if (page < 1 or pageSize < 1) []
    else (items drop ((page - 1) * pageSize)) take pageSize

/**
* Builds an object from an array of keys and an array of values, paired by position.
* Extra keys or values beyond the shorter array are ignored.
*
* * @param keys The field names.
* * @param values The field values.
* * @return An object pairing each key with the value at the same index.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import zipToObject from utilities::Arrays
* output application/json
* ---
* zipToObject(["id", "name", "active"], [101, "Ana", true])
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* { "id": 101, "name": "Ana", "active": true }
* ----
**/
fun zipToObject(keys: Array<String>, values: Array): Object =
    { ((keys zip values) map ((pair) -> { (pair[0]): pair[1] })) }

/**
* Sorts an array in descending order of the value a selector returns. The core `orderBy` only sorts ascending.
*
* * @param items The array to sort.
* * @param selector A function returning the value to sort by.
* * @return The array sorted from the largest to the smallest selected value.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import sortDescBy from utilities::Arrays
* output application/json
* ---
* sortDescBy([{n: "a", total: 5}, {n: "b", total: 20}, {n: "c", total: 10}], (item) -> item.total)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [{"n": "b", "total": 20}, {"n": "c", "total": 10}, {"n": "a", "total": 5}]
* ----
**/
fun sortDescBy(items: Array, selector: (item: Any) -> Any): Array =
    if (isEmpty(items)) []
    else (items orderBy ((item) -> selector(item)))[-1 to 0]

/**
* Calculates the average of the numbers a selector returns for each item.
*
* * @param items The array of items.
* * @param selector A function returning the number to average for an item.
* * @return The average, or `null` for an empty array.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import averageBy from utilities::Arrays
* ---
* averageBy([{price: 10}, {price: 20}, {price: 60}], (item) -> item.price)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* 30
* ----
**/
fun averageBy(items: Array, selector: (item: Any) -> Number): Number | Null =
    if (isEmpty(items)) null
    else avg(items map ((item) -> selector(item)))
