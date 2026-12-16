%dw 2.0
import * from dw::test::Tests
import * from dw::test::Asserts

import * from utilities::Objects

var order = { order: { id: 7, items: [{ sku: "A-1" }, { sku: "B-2" }], note: null } }
---
"Objects" describedBy [

    "removeNullValues" describedBy [
        "It should remove null fields and items recursively" in do {
            removeNullValues({ name: "Ana", phone: null, tags: ["a", null], address: { line2: null, city: "Manila" } })
                must equalTo({ name: "Ana", tags: ["a"], address: { city: "Manila" } })
        },
        "It should keep empty strings and arrays" in do {
            removeNullValues({ a: "", b: [], c: null }) must equalTo({ a: "", b: [] })
        }
    ],

    "removeEmptyValues" describedBy [
        "It should remove empty values, including those that become empty" in do {
            removeEmptyValues({ name: "Ana", note: "", tags: [], address: { line2: null } }) must equalTo({ name: "Ana" })
        },
        "It should keep zero and false" in do {
            removeEmptyValues({ count: 0, active: false, list: [null, "x", ""] }) must equalTo({ count: 0, active: false, list: ["x"] })
        }
    ],

    "pick and omit" describedBy [
        "pick should keep only the listed fields" in do {
            pick({ id: 1, name: "Ana", password: "secret" }, ["id", "name", "missing"]) must equalTo({ id: 1, name: "Ana" })
        },
        "omit should remove the listed fields" in do {
            omit({ id: 1, name: "Ana", password: "secret" }, ["password"]) must equalTo({ id: 1, name: "Ana" })
        }
    ],

    "renameKeys" describedBy [
        "It should rename mapped keys and keep the others" in do {
            renameKeys({ cust_id: 7, cust_nm: "Ana", active: true }, { cust_id: "customerId", cust_nm: "customerName" })
                must equalTo({ customerId: 7, customerName: "Ana", active: true })
        }
    ],

    "deepMerge" describedBy [
        "It should merge nested objects and let override win" in do {
            deepMerge(
                { http: { host: "localhost", port: 8081 }, retries: 3 },
                { http: { port: 443 }, timeout: 30 }
            ) must equalTo({ http: { host: "localhost", port: 443 }, retries: 3, timeout: 30 })
        },
        "It should replace arrays instead of merging them" in do {
            deepMerge({ tags: ["a", "b"] }, { tags: ["c"] }) must equalTo({ tags: ["c"] })
        },
        "It should let a scalar override an object" in do {
            deepMerge({ http: { port: 1 } }, { http: "disabled" }) must equalTo({ http: "disabled" })
        }
    ],

    "flattenObject" describedBy [
        "It should flatten nested objects and arrays into paths" in do {
            flattenObject({ user: { name: "Ana", roles: ["admin", "dev"] } })
                must equalTo({ "user.name": "Ana", "user.roles.0": "admin", "user.roles.1": "dev" })
        },
        "It should support a custom separator and keep empty containers" in do {
            flattenObject({ a: { b: 1, c: {}, d: [] } }, "_") must equalTo({ a_b: 1, a_c: {}, a_d: [] })
        }
    ],

    "getPath" describedBy [
        "It should read nested values and array indexes" in do {
            [getPath(order, "order.items.1.sku"), getPath(order, "order.id")] must equalTo(["B-2", 7])
        },
        "It should return null for missing paths" in do {
            [getPath(order, "order.items.5.sku"), getPath(order, "order.customer.name"), getPath(order, "order.items.x")] must equalTo([null, null, null])
        },
        "It should support a custom separator" in do {
            getPath(order, "order/items/0/sku", "/") must equalTo("A-1")
        }
    ],

    "hasPath" describedBy [
        "It should be true for existing paths, even with null values" in do {
            [hasPath(order, "order.note"), hasPath(order, "order.items.0.sku")] must equalTo([true, true])
        },
        "It should be false for missing paths" in do {
            [hasPath(order, "order.missing"), hasPath(order, "order.items.9"), hasPath(order, "order.id.deeper")] must equalTo([false, false, false])
        }
    ],

    "key transformations" describedBy [
        "mapKeysDeep should rename keys at every level" in do {
            mapKeysDeep({ Id: 1, Lines: [{ Sku: "A" }] }, (key) -> lower(key)) must equalTo({ id: 1, lines: [{ sku: "A" }] })
        },
        "keysToCamelCase" in do {
            keysToCamelCase({ first_name: "Ana", home_address: { postal_code: "1000" } })
                must equalTo({ firstName: "Ana", homeAddress: { postalCode: "1000" } })
        },
        "keysToSnakeCase" in do {
            keysToSnakeCase({ firstName: "Ana", homeAddress: { postalCode: "1000" }, list: [{ itemId: 1 }] })
                must equalTo({ first_name: "Ana", home_address: { postal_code: "1000" }, list: [{ item_id: 1 }] })
        }
    ],

    "invertObject" describedBy [
        "It should swap keys and values" in do {
            invertObject({ A: "Active", I: "Inactive" }) must equalTo({ Active: "A", Inactive: "I" })
        }
    ]
]
