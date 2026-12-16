%dw 2.0
import * from dw::test::Tests
import * from dw::test::Asserts

import * from utilities::Arrays

var products = [{id: "A1", name: "Pen"}, {id: "B2", name: "Ink"}, {id: "A1", name: "Pencil"}]
---
"Arrays" describedBy [

    "ensureArray" describedBy [
        "It should wrap single values and keep arrays" in do {
            [ensureArray(null), ensureArray("a"), ensureArray(["a", "b"]), ensureArray({k: 1})] must equalTo([[], ["a"], ["a", "b"], [{k: 1}]])
        }
    ],

    "compact" describedBy [
        "It should remove only null items" in do {
            compact([1, null, 0, "", null, false]) must equalTo([1, 0, "", false])
        }
    ],

    "flattenDeep" describedBy [
        "It should flatten any depth" in do {
            flattenDeep([1, [2, [3, [4]]], 5]) must equalTo([1, 2, 3, 4, 5])
        },
        "It should handle empty arrays" in do {
            flattenDeep([[], [[]]]) must equalTo([])
        }
    ],

    "indexBy" describedBy [
        "It should key items by the selector and keep the first duplicate" in do {
            indexBy(products, (item) -> item.id) must equalTo({
                A1: {id: "A1", name: "Pen"},
                B2: {id: "B2", name: "Ink"}
            })
        },
        "It should return an empty object for an empty array" in do {
            indexBy([], (item) -> item.id) must equalTo({})
        }
    ],

    "frequencies" describedBy [
        "It should count occurrences of each value" in do {
            frequencies(["NEW", "PAID", "NEW", "SHIPPED", "NEW"]) must equalTo({NEW: 3, PAID: 1, SHIPPED: 1})
        }
    ],

    "findDuplicates" describedBy [
        "It should list each duplicated value once" in do {
            findDuplicates(["A1", "B2", "A1", "C3", "B2", "A1"]) must equalTo(["A1", "B2"])
        },
        "It should return an empty array when there are no duplicates" in do {
            findDuplicates([1, 2, 3]) must equalTo([])
        }
    ],

    "set operations" describedBy [
        "difference" in do {
            difference([1, 2, 3, 4], [2, 4]) must equalTo([1, 3])
        },
        "intersection" in do {
            intersection([1, 2, 2, 3], [2, 3, 4]) must equalTo([2, 3])
        },
        "union" in do {
            union([1, 2, 3], [3, 4, 1]) must equalTo([1, 2, 3, 4])
        }
    ],

    "paginate" describedBy [
        "It should return the requested page" in do {
            paginate([1, 2, 3, 4, 5, 6, 7], 2, 3) must equalTo([4, 5, 6])
        },
        "It should return a partial last page" in do {
            paginate([1, 2, 3, 4, 5, 6, 7], 3, 3) must equalTo([7])
        },
        "It should return an empty array for out-of-range or invalid pages" in do {
            [paginate([1, 2], 5, 3), paginate([1, 2], 0, 3), paginate([1, 2], 1, 0)] must equalTo([[], [], []])
        }
    ],

    "zipToObject" describedBy [
        "It should pair keys and values" in do {
            zipToObject(["id", "name", "active"], [101, "Ana", true]) must equalTo({id: 101, name: "Ana", active: true})
        },
        "It should ignore extra keys" in do {
            zipToObject(["a", "b", "c"], [1, 2]) must equalTo({a: 1, b: 2})
        }
    ],

    "sortDescBy" describedBy [
        "It should sort from largest to smallest" in do {
            sortDescBy([{n: "a", total: 5}, {n: "b", total: 20}, {n: "c", total: 10}], (item) -> item.total) map $.n must equalTo(["b", "c", "a"])
        },
        "It should handle empty arrays" in do {
            sortDescBy([], (item) -> item) must equalTo([])
        }
    ],

    "averageBy" describedBy [
        "It should average the selected numbers" in do {
            averageBy([{price: 10}, {price: 20}, {price: 60}], (item) -> item.price) must equalTo(30)
        },
        "It should return null for an empty array" in do {
            averageBy([], (item) -> item.price) must equalTo(null)
        }
    ]
]
