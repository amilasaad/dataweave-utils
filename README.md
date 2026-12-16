<div align="center">
  <img width="1200" height="475" alt="DataWeave Utilities Banner" src="/assets/images/dwx-logo.png" />
</div>

# DataWeave Utilities (`dataweave-utils`)

[![Maven Central](https://img.shields.io/maven-central/v/io.github.amilasaad/dataweave-utils.svg?label=Maven%20Central)](https://central.sonatype.com/artifact/io.github.amilasaad/dataweave-utils)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Docs](https://img.shields.io/badge/docs-dataweave--utilities.vercel.app-ff6a1a.svg)](https://dataweave-utilities.vercel.app)

📖 **Documentation:** browse every function with signatures, parameters and examples at **[dataweave-utilities.vercel.app](https://dataweave-utilities.vercel.app)**.

A lightweight, reusable **DataWeave 2.x utility library** designed to simplify common transformation, validation, and data processing tasks in MuleSoft applications.

DataWeave Utilities provides a collection of reusable modules for working with strings, arrays, objects, dates, numbers, validation, JSON and query strings, HTTP APIs and sensitive data masking.

The goal is to help MuleSoft developers write cleaner, more consistent, and maintainable DataWeave code by reducing repetitive utility logic across projects.

---

# ✨ Features

- **Lightweight and dependency-free:** built only on the DataWeave core modules
- **Modular imports:** import a single function or a whole module
- **Null-safe string helpers:** string functions accept `null` and return `null`
- **Fully tested:** every documented example is covered by the DataWeave Testing Framework
- **Complements the core library:** no duplicates of functions DataWeave already provides, such as `isBlank`, `partition` or `daysBetween`

| Module | Import | Purpose |
|--------|--------|---------|
| Strings | `utilities::Strings` | Case conversion, cleaning, truncating and splitting text |
| Arrays | `utilities::Arrays` | Set operations, lookups, pagination and normalizing lists |
| Objects | `utilities::Objects` | Picking, renaming, merging, flattening and cleaning objects |
| Dates | `utilities::Dates` | Epoch conversion, time zones, business days and calendar helpers |
| Numbers | `utilities::Numbers` | Rounding, percentages, safe division and number formatting |
| Validation | `utilities::Validation` | Format checks and required-field validation |
| Conversions | `utilities::Conversions` | Booleans, JSON strings and URL query strings |
| Http | `utilities::Http` | API error responses, pagination and status code helpers |
| Mask | `utilities::Mask` | Masking sensitive data |

---

# 🚀 Usage

Import the functions you need in any DataWeave script, such as a Transform Message component:

```dataweave
%dw 2.0
import keysToCamelCase, removeNullValues from utilities::Objects
import formatCurrency from utilities::Numbers
import buildPagedResponse from utilities::Http
output application/json
---
buildPagedResponse(
    removeNullValues(keysToCamelCase(payload.order_lines)) map (line) -> line ++ {
        displayTotal: formatCurrency(line.lineTotal)
    },
    attributes.queryParams.page default 1,
    20
)
```

Or import a whole module with `import * from utilities::Strings`.

> When you also import a core module with `*` (for example `dw::core::Strings`), import this library's functions by name to keep the two apart.

---

# 📚 Included Functions Summary

## String Utilities (`utilities::Strings`)

| Function | Description |
|----------|-------------|
| `isNotBlank()` | Checks that a string has at least one non-whitespace character |
| `defaultIfBlank()` | Returns a fallback when a string is `null`, empty or whitespace |
| `splitWords()` | Splits text into words across camelCase, snake_case, kebab-case, spaces and acronyms |
| `capitalizeFirst()` | Upper-cases only the first character |
| `toCamelCase()` | Converts text to camelCase |
| `toPascalCase()` | Converts text to PascalCase |
| `toSnakeCase()` | Converts text to snake_case |
| `toKebabCase()` | Converts text to kebab-case |
| `toConstantCase()` | Converts text to CONSTANT_CASE |
| `toTitleCase()` | Converts text to Title Case |
| `truncate()` | Shortens text to a maximum length with a suffix such as `...` |
| `normalizeWhitespace()` | Trims text and collapses repeated whitespace |
| `removeSpecialChars()` | Keeps only letters, digits and whitespace |
| `slugify()` | Builds a URL-friendly slug |
| `stripHtml()` | Removes HTML or XML tags |
| `initials()` | Builds initials from a name |
| `equalsIgnoreCase()` | Compares two strings ignoring case |
| `containsIgnoreCase()` | Searches a string ignoring case |
| `splitAndTrim()` | Splits a delimited string, trimming items and dropping empty ones |

---

## Array Utilities (`utilities::Arrays`)

| Function | Description |
|----------|-------------|
| `ensureArray()` | Wraps a single value in an array, which is useful for repeating XML elements |
| `compact()` | Removes `null` items |
| `flattenDeep()` | Flattens nested arrays to any depth |
| `indexBy()` | Builds a lookup object keyed by a selector |
| `frequencies()` | Counts occurrences of each value |
| `findDuplicates()` | Lists values that appear more than once |
| `difference()` | Returns items of one array that are not in another |
| `intersection()` | Returns items found in both arrays |
| `union()` | Combines arrays without duplicates |
| `paginate()` | Returns one page of an array |
| `zipToObject()` | Builds an object from arrays of keys and values |
| `sortDescBy()` | Sorts in descending order |
| `averageBy()` | Averages a selected numeric value |

---

## Object Utilities (`utilities::Objects`)

| Function | Description |
|----------|-------------|
| `removeNullValues()` | Recursively removes `null` fields and items |
| `removeEmptyValues()` | Recursively removes `null`, `""`, `[]` and `{}` |
| `pick()` | Keeps only the listed fields |
| `omit()` | Removes the listed fields |
| `renameKeys()` | Renames fields using an old-to-new mapping |
| `deepMerge()` | Recursively merges two objects |
| `flattenObject()` | Flattens nested structures into `path.to.field` keys |
| `getPath()` | Reads a nested value with a path such as `order.items.0.sku` |
| `hasPath()` | Checks whether a nested path exists |
| `mapKeysDeep()` | Recursively renames every key with a function |
| `keysToCamelCase()` | Recursively converts keys to camelCase |
| `keysToSnakeCase()` | Recursively converts keys to snake_case |
| `invertObject()` | Swaps keys and values |

---

## Date Utilities (`utilities::Dates`)

| Function | Description |
|----------|-------------|
| `toEpochMillis()` | Converts a DateTime to Unix epoch milliseconds |
| `fromEpochMillis()` | Converts Unix epoch milliseconds to a UTC DateTime |
| `toUTC()` | Converts a DateTime to UTC |
| `convertTimeZone()` | Converts a DateTime to another time zone |
| `isWeekend()` | Checks for Saturday or Sunday |
| `isBusinessDay()` | Checks for Monday to Friday |
| `addBusinessDays()` | Adds or subtracts business days, skipping weekends |
| `businessDaysBetween()` | Counts business days in a range, including both ends |
| `ageInYears()` | Calculates age in completed years |
| `firstDayOfMonth()` | Returns the first day of the month |
| `lastDayOfMonth()` | Returns the last day of the month, including in leap years |
| `quarterOf()` | Returns the calendar quarter (1 to 4) |
| `isDateInRange()` | Checks whether a date falls within a range |

---

## Number Utilities (`utilities::Numbers`)

| Function | Description |
|----------|-------------|
| `roundTo()` | Rounds to a number of decimal places |
| `clamp()` | Limits a number to a range |
| `isBetween()` | Checks whether a number falls within a range |
| `safeDivide()` | Divides, returning a fallback when dividing by zero |
| `percentage()` | Calculates what percentage one number is of another |
| `percentChange()` | Calculates the percentage change between two values |
| `formatNumber()` | Formats a number with a pattern such as `#,##0.00` |
| `formatCurrency()` | Formats a currency amount such as `$1,234.50` |
| `median()` | Calculates the median of a list of numbers |

---

## Validation Utilities (`utilities::Validation`)

| Function | Description |
|----------|-------------|
| `isEmail()` | Validates whether a string matches a valid email address format |
| `isUUID()` | Validates whether a string matches a valid UUID format following RFC 4122 |
| `isURL()` | Validates an absolute HTTP or HTTPS URL |
| `isIPv4()` | Validates an IPv4 address |
| `isPhoneE164()` | Validates an international phone number in E.164 format |
| `isCreditCard()` | Validates a payment card number with the Luhn checksum |
| `isValidDate()` | Validates a real calendar date in a given format, rejecting dates such as `2024-02-30` |
| `isJson()` | Checks whether a string is well-formed JSON |
| `missingFields()` | Lists required fields that are absent, `null` or blank |
| `hasRequiredFields()` | Checks that all required fields are present |

---

## Conversion Utilities (`utilities::Conversions`)

| Function | Description |
|----------|-------------|
| `parseBoolean()` | Converts values such as `"yes"`, `"Y"`, `"1"` or `"off"` to a Boolean |
| `parseJsonOrDefault()` | Parses JSON text, returning a fallback when it is invalid |
| `toJsonString()` | Serializes a value to a JSON string |
| `toQueryString()` | Builds a URL-encoded query string from an object |
| `parseQueryString()` | Parses a query string into an object |

---

## HTTP & API Utilities (`utilities::Http`)

| Function | Description |
|----------|-------------|
| `httpStatusText()` | Returns the reason phrase for a status code, such as `Not Found` |
| `isSuccessStatus()` | Checks for a 2xx status |
| `isClientError()` | Checks for a 4xx status |
| `isServerError()` | Checks for a 5xx status |
| `isRetryableStatus()` | Checks for statuses that are usually safe to retry (408, 429, 500, 502, 503, 504) |
| `buildErrorResponse()` | Builds a consistent API error body |
| `buildPaginationMeta()` | Builds page, total and navigation metadata |
| `buildPagedResponse()` | Slices a list into a page and adds pagination metadata |

---

## Masking Utilities (`utilities::Mask`)

| Function | Description |
|----------|-------------|
| `maskFirst()` | Masks the first N characters while keeping the remaining characters visible |
| `maskLast()` | Masks the last N characters while keeping the leading characters visible |
| `maskMid()` | Masks the middle portion of a string while keeping characters visible at both ends |
| `maskCustom()` | Masks a custom character range using a starting index and length |
| `maskNestedPayload()` | Recursively masks sensitive values inside nested Objects and Arrays |

---

# 📦 Installation

Add the dependency to your Mule application's `pom.xml`.

```xml
<dependency>
    <groupId>io.github.amilasaad</groupId>
    <artifactId>dataweave-utils</artifactId>
    <version>1.1.0</version>
</dependency>
```
---

# 📄 License

This project is licensed under the **MIT License**.

See the [LICENSE](https://opensource.org/licenses/MIT) file for details.

---

# ⭐ Support the Project

If this library helps improve your MuleSoft or DataWeave development workflow, consider giving it a ⭐ on GitHub.

Your support helps other developers discover the project and encourages the continued development of new DataWeave utilities.