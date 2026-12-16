%dw 2.0
import repeat from dw::core::Strings

/**
* Rounds a number to a given number of decimal places, rounding halves away from zero.
* The core `round` only rounds to whole numbers.
*
* * @param value The number to round.
* * @param decimals The number of decimal places. Defaults to `2`.
* * @return The rounded number.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import roundTo from utilities::Numbers
* ---
* roundTo(2.345)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* 2.35
* ----
**/
fun roundTo(value: Number, decimals: Number = 2): Number = do {
    var factor = pow(10, decimals)
    ---
    round(value * factor) / factor
}

/**
* Limits a number to a range.
*
* * @param value The number to limit.
* * @param minValue The lowest allowed value.
* * @param maxValue The highest allowed value.
* * @return `minValue` if `value` is below it, `maxValue` if `value` is above it, otherwise `value`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import clamp from utilities::Numbers
* ---
* clamp(150, 1, 100)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* 100
* ----
**/
fun clamp(value: Number, minValue: Number, maxValue: Number): Number =
    if (value < minValue) minValue
    else if (value > maxValue) maxValue
    else value

/**
* Checks whether a number falls within a range, including both ends.
*
* * @param value The number to check.
* * @param minValue The lowest value of the range.
* * @param maxValue The highest value of the range.
* * @return `true` if `minValue <= value <= maxValue`, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isBetween from utilities::Numbers
* ---
* isBetween(18, 18, 65)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* true
* ----
**/
fun isBetween(value: Number, minValue: Number, maxValue: Number): Boolean =
    value >= minValue and value <= maxValue

/**
* Divides two numbers, returning a fallback instead of failing when the divisor is zero.
*
* * @param numerator The number to divide.
* * @param denominator The number to divide by.
* * @param defaultValue The value returned when `denominator` is `0`. Defaults to `0`.
* * @return The quotient, or `defaultValue` when dividing by zero.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import safeDivide from utilities::Numbers
* ---
* [safeDivide(10, 4), safeDivide(10, 0)]
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [2.5, 0]
* ----
**/
fun safeDivide(numerator: Number, denominator: Number, defaultValue: Number = 0): Number =
    if (denominator == 0) defaultValue else numerator / denominator

/**
* Calculates what percentage one number is of another.
*
* * @param part The partial amount.
* * @param total The total amount.
* * @param decimals The number of decimal places. Defaults to `2`.
* * @return The percentage, rounded. Returns `0` when `total` is `0`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import percentage from utilities::Numbers
* ---
* percentage(1, 3)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* 33.33
* ----
**/
fun percentage(part: Number, total: Number, decimals: Number = 2): Number =
    if (total == 0) 0 else roundTo((part / total) * 100, decimals)

/**
* Calculates the percentage change from an old value to a new value.
*
* * @param oldValue The original value.
* * @param newValue The new value.
* * @param decimals The number of decimal places. Defaults to `2`.
* * @return The change in percent (negative for a decrease), or `null` when `oldValue` is `0`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import percentChange from utilities::Numbers
* ---
* percentChange(80, 100)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* 25
* ----
**/
fun percentChange(oldValue: Number, newValue: Number, decimals: Number = 2): Number | Null =
    if (oldValue == 0) null
    else roundTo(((newValue - oldValue) / abs(oldValue)) * 100, decimals)

/**
* Formats a number using a `java.text.DecimalFormat` pattern. Halves are rounded up.
*
* * @param value The number to format.
* * @param pattern The format pattern. Defaults to `"#,##0.00"`.
* * @return The formatted string.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import formatNumber from utilities::Numbers
* ---
* formatNumber(1234567.891)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "1,234,567.89"
* ----
**/
fun formatNumber(value: Number, pattern: String = "#,##0.00"): String =
    "" ++ (value as String {format: pattern})

/**
* Formats a number as a currency amount with thousands separators and a currency symbol.
* Negative amounts put the minus sign before the symbol.
*
* * @param value The amount.
* * @param symbol The currency symbol or code. Defaults to `"$"`.
* * @param decimals The number of decimal places. Defaults to `2`.
* * @return The formatted amount.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import formatCurrency from utilities::Numbers
* ---
* [formatCurrency(1234.5), formatCurrency(-99.999, "₱")]
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* ["$1,234.50", "-₱100.00"]
* ----
**/
fun formatCurrency(value: Number, symbol: String = "\$", decimals: Number = 2): String = do {
    var pattern = if (decimals > 0) "#,##0." ++ ("0" repeat decimals) else "#,##0"
    ---
    (if (value < 0) "-" else "") ++ symbol ++ formatNumber(abs(value), pattern)
}

/**
* Calculates the median of an array of numbers.
*
* * @param values The numbers.
* * @return The middle value, the average of the two middle values for an even count, or `null` for an empty array.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import median from utilities::Numbers
* ---
* [median([7, 1, 3]), median([4, 1, 3, 2])]
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [3, 2.5]
* ----
**/
fun median(values: Array<Number>): Number | Null =
    if (isEmpty(values)) null
    else do {
        var sorted = values orderBy $
        var count = sizeOf(sorted)
        var middle = floor(count / 2)
        ---
        if (isOdd(count)) sorted[middle]
        else (sorted[middle - 1] + sorted[middle]) / 2
    }
