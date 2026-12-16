%dw 2.0
import * from dw::test::Tests
import * from dw::test::Asserts

import * from utilities::Numbers
---
"Numbers" describedBy [

    "roundTo" describedBy [
        "It should round halves away from zero" in do {
            [roundTo(2.345), roundTo(2.344), roundTo(-2.345), roundTo(1234.5678, 1), roundTo(2.5, 0)] must equalTo([2.35, 2.34, -2.35, 1234.6, 3])
        }
    ],

    "clamp and isBetween" describedBy [
        "clamp" in do {
            [clamp(150, 1, 100), clamp(-5, 1, 100), clamp(50, 1, 100)] must equalTo([100, 1, 50])
        },
        "isBetween should include both ends" in do {
            [isBetween(18, 18, 65), isBetween(65, 18, 65), isBetween(17, 18, 65)] must equalTo([true, true, false])
        }
    ],

    "safeDivide" describedBy [
        "It should divide or return the default on zero" in do {
            [safeDivide(10, 4), safeDivide(10, 0), safeDivide(10, 0, -1)] must equalTo([2.5, 0, -1])
        }
    ],

    "percentage and percentChange" describedBy [
        "percentage" in do {
            [percentage(1, 3), percentage(50, 200), percentage(1, 0), percentage(2, 3, 0)] must equalTo([33.33, 25, 0, 67])
        },
        "percentChange" in do {
            [percentChange(80, 100), percentChange(100, 80), percentChange(-50, -25), percentChange(0, 10)] must equalTo([25, -20, 50, null])
        }
    ],

    "formatting" describedBy [
        "formatNumber" in do {
            [formatNumber(1234567.891), formatNumber(0.5, "0%"), formatNumber(42, "000000")] must equalTo(["1,234,567.89", "50%", "000042"])
        },
        "formatCurrency" in do {
            [formatCurrency(1234.5), formatCurrency(-99.999, "₱"), formatCurrency(1000, "EUR ", 0), formatCurrency(0)]
                must equalTo(["\$1,234.50", "-₱100.00", "EUR 1,000", "\$0.00"])
        }
    ],

    "median" describedBy [
        "It should handle odd and even counts" in do {
            [median([7, 1, 3]), median([4, 1, 3, 2]), median([5]), median([])] must equalTo([3, 2.5, 5, null])
        }
    ]
]
