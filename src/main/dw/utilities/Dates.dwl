%dw 2.0
import days from dw::core::Periods

/**
* Converts a DateTime to Unix epoch milliseconds.
*
* * @param value The DateTime to convert.
* * @return The number of milliseconds since `1970-01-01T00:00:00Z`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import toEpochMillis from utilities::Dates
* ---
* toEpochMillis(|2024-01-01T00:00:00Z|)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* 1704067200000
* ----
**/
fun toEpochMillis(value: DateTime): Number =
    (value as Number {unit: "milliseconds"}) as Number

/**
* Converts Unix epoch milliseconds to a UTC DateTime.
*
* * @param value The number of milliseconds since `1970-01-01T00:00:00Z`.
* * @return The corresponding DateTime in UTC.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import fromEpochMillis from utilities::Dates
* ---
* fromEpochMillis(1704067200000)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* |2024-01-01T00:00:00Z|
* ----
**/
fun fromEpochMillis(value: Number): DateTime =
    (value as DateTime {unit: "milliseconds"}) as DateTime

/**
* Converts a DateTime to UTC, keeping the same instant.
*
* * @param value The DateTime to convert.
* * @return The same instant expressed in UTC.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import toUTC from utilities::Dates
* ---
* toUTC(|2024-01-01T10:00:00-05:00|)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* |2024-01-01T15:00:00Z|
* ----
**/
fun toUTC(value: DateTime): DateTime = value >> "UTC"

/**
* Converts a DateTime to another time zone, keeping the same instant.
*
* * @param value The DateTime to convert.
* * @param zone A time zone ID such as `"Asia/Manila"` or an offset such as `"+08:00"`.
* * @return The same instant expressed in the target time zone.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import convertTimeZone from utilities::Dates
* ---
* convertTimeZone(|2024-01-01T00:00:00Z|, "+08:00")
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* |2024-01-01T08:00:00+08:00|
* ----
**/
fun convertTimeZone(value: DateTime, zone: String): DateTime = value >> zone

/**
* Checks whether a date falls on a Saturday or Sunday.
*
* * @param value The Date, DateTime or LocalDateTime to check.
* * @return `true` for Saturday and Sunday, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isWeekend from utilities::Dates
* ---
* isWeekend(|2024-03-09|)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* true
* ----
**/
fun isWeekend(value: Date | DateTime | LocalDateTime): Boolean =
    [6, 7] contains value.dayOfWeek

/**
* Checks whether a date falls on a weekday (Monday to Friday). Public holidays are not considered.
*
* * @param value The Date, DateTime or LocalDateTime to check.
* * @return `true` for Monday to Friday, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isBusinessDay from utilities::Dates
* ---
* isBusinessDay(|2024-03-11|)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* true
* ----
**/
fun isBusinessDay(value: Date | DateTime | LocalDateTime): Boolean =
    not isWeekend(value)

/**
* Adds (or, with a negative count, subtracts) business days to a date, skipping Saturdays and Sundays.
* Public holidays are not considered.
*
* * @param value The starting date.
* * @param count The number of business days to add. Use a negative number to go back.
* * @return The resulting date.
*
* === Example
*
* This example adds 3 business days to a Friday.
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import addBusinessDays from utilities::Dates
* ---
* addBusinessDays(|2024-03-08|, 3)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* |2024-03-13|
* ----
**/
fun addBusinessDays(value: Date, count: Number): Date =
    if (count == 0) value
    else do {
        var step = if (count > 0) 1 else -1
        var next = if (count > 0) value + days(1) else value - days(1)
        ---
        if (isWeekend(next)) addBusinessDays(next, count)
        else addBusinessDays(next, count - step)
    }

/**
* Counts the business days (Monday to Friday) between two dates, including both the start and end dates,
* like the spreadsheet function `NETWORKDAYS`. Public holidays are not considered.
*
* * @param startDate The first date of the range.
* * @param endDate The last date of the range.
* * @return The number of business days in the range, or `0` when `endDate` is before `startDate`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import businessDaysBetween from utilities::Dates
* ---
* businessDaysBetween(|2024-03-04|, |2024-03-15|)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* 10
* ----
**/
fun businessDaysBetween(startDate: Date, endDate: Date): Number =
    if (endDate < startDate) 0
    else sizeOf(
        ((0 to daysBetween(startDate, endDate)) map ((offset) -> startDate + days(offset)))
            filter ((day) -> not isWeekend(day))
    )

/**
* Calculates a person's age in full years on a given date.
*
* * @param birthDate The date of birth.
* * @param asOf The date to calculate the age on. Defaults to today.
* * @return The age in completed years.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import ageInYears from utilities::Dates
* ---
* ageInYears(|1990-06-15|, |2024-06-14|)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* 33
* ----
**/
fun ageInYears(birthDate: Date, asOf: Date = now() as Date): Number = do {
    var hadBirthdayThisYear =
        (asOf.month > birthDate.month) or
        ((asOf.month == birthDate.month) and (asOf.day >= birthDate.day))
    ---
    asOf.year - birthDate.year - (if (hadBirthdayThisYear) 0 else 1)
}

/**
* Returns the first day of the month of a date.
*
* * @param value The date.
* * @return The first day of the same month.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import firstDayOfMonth from utilities::Dates
* ---
* firstDayOfMonth(|2024-02-17|)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* |2024-02-01|
* ----
**/
fun firstDayOfMonth(value: Date): Date =
    value - days(value.day - 1)

/**
* Returns the last day of the month of a date, taking leap years into account.
*
* * @param value The date.
* * @return The last day of the same month.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import lastDayOfMonth from utilities::Dates
* ---
* lastDayOfMonth(|2024-02-17|)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* |2024-02-29|
* ----
**/
fun lastDayOfMonth(value: Date): Date =
    (firstDayOfMonth(value) + |P1M|) - |P1D|

/**
* Returns the calendar quarter (1 to 4) of a date.
*
* * @param value The Date, DateTime or LocalDateTime.
* * @return The quarter number: `1` for January to March, up to `4` for October to December.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import quarterOf from utilities::Dates
* ---
* quarterOf(|2024-08-20|)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* 3
* ----
**/
fun quarterOf(value: Date | DateTime | LocalDateTime): Number =
    ceil(value.month / 3)

/**
* Checks whether a date falls within a range, including both ends.
*
* * @param value The date to check.
* * @param startDate The first date of the range.
* * @param endDate The last date of the range.
* * @return `true` if `startDate <= value <= endDate`, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isDateInRange from utilities::Dates
* ---
* isDateInRange(|2024-03-31|, |2024-03-01|, |2024-03-31|)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* true
* ----
**/
fun isDateInRange(value: Date, startDate: Date, endDate: Date): Boolean =
    value >= startDate and value <= endDate
