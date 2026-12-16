%dw 2.0
import * from dw::test::Tests
import * from dw::test::Asserts

import * from utilities::Dates
---
"Dates" describedBy [

    "epoch conversions" describedBy [
        "toEpochMillis" in do {
            toEpochMillis(|2024-01-01T00:00:00Z|) must equalTo(1704067200000)
        },
        "fromEpochMillis" in do {
            fromEpochMillis(1704067200000) must equalTo(|2024-01-01T00:00:00Z|)
        },
        "It should round-trip" in do {
            fromEpochMillis(toEpochMillis(|2024-06-15T12:30:45.123Z|)) must equalTo(|2024-06-15T12:30:45.123Z|)
        }
    ],

    "time zones" describedBy [
        "toUTC should keep the instant" in do {
            (toUTC(|2024-01-01T10:00:00-05:00|) as String) must equalTo("2024-01-01T15:00:00Z")
        },
        "convertTimeZone should keep the instant" in do {
            (convertTimeZone(|2024-01-01T00:00:00Z|, "+08:00") as String) must equalTo("2024-01-01T08:00:00+08:00")
        }
    ],

    "weekends and business days" describedBy [
        "isWeekend" in do {
            [isWeekend(|2024-03-09|), isWeekend(|2024-03-10|), isWeekend(|2024-03-11|)] must equalTo([true, true, false])
        },
        "isBusinessDay" in do {
            [isBusinessDay(|2024-03-11|), isBusinessDay(|2024-03-09T10:00:00Z|)] must equalTo([true, false])
        },
        "addBusinessDays should skip weekends" in do {
            addBusinessDays(|2024-03-08|, 3) must equalTo(|2024-03-13|)
        },
        "addBusinessDays should go back with a negative count" in do {
            addBusinessDays(|2024-03-11|, -1) must equalTo(|2024-03-08|)
        },
        "addBusinessDays with zero should return the same date" in do {
            addBusinessDays(|2024-03-09|, 0) must equalTo(|2024-03-09|)
        },
        "businessDaysBetween should count both ends" in do {
            [
                businessDaysBetween(|2024-03-04|, |2024-03-15|),
                businessDaysBetween(|2024-03-04|, |2024-03-04|),
                businessDaysBetween(|2024-03-09|, |2024-03-10|),
                businessDaysBetween(|2024-03-15|, |2024-03-04|)
            ] must equalTo([10, 1, 0, 0])
        }
    ],

    "ageInYears" describedBy [
        "It should count completed years" in do {
            [ageInYears(|1990-06-15|, |2024-06-14|), ageInYears(|1990-06-15|, |2024-06-15|), ageInYears(|2000-02-29|, |2024-03-01|)] must equalTo([33, 34, 24])
        }
    ],

    "month helpers" describedBy [
        "firstDayOfMonth" in do {
            firstDayOfMonth(|2024-02-17|) must equalTo(|2024-02-01|)
        },
        "lastDayOfMonth should handle leap years and 31-day months" in do {
            [lastDayOfMonth(|2024-02-17|), lastDayOfMonth(|2023-02-01|), lastDayOfMonth(|2024-12-31|), lastDayOfMonth(|2024-04-30|)]
                must equalTo([|2024-02-29|, |2023-02-28|, |2024-12-31|, |2024-04-30|])
        },
        "quarterOf" in do {
            [quarterOf(|2024-01-01|), quarterOf(|2024-03-31|), quarterOf(|2024-08-20|), quarterOf(|2024-12-31T23:59:59Z|)] must equalTo([1, 1, 3, 4])
        }
    ],

    "isDateInRange" describedBy [
        "It should include both ends" in do {
            [
                isDateInRange(|2024-03-31|, |2024-03-01|, |2024-03-31|),
                isDateInRange(|2024-03-01|, |2024-03-01|, |2024-03-31|),
                isDateInRange(|2024-04-01|, |2024-03-01|, |2024-03-31|)
            ] must equalTo([true, true, false])
        }
    ]
]
