%dw 2.0
import * from dw::test::Tests
import * from dw::test::Asserts

import * from utilities::Http
---
"Http" describedBy [

    "httpStatusText" describedBy [
        "It should return reason phrases and a fallback" in do {
            [httpStatusText(200), httpStatusText(404), httpStatusText(503), httpStatusText(799)] must equalTo(["OK", "Not Found", "Service Unavailable", "Unknown Status"])
        }
    ],

    "status classes" describedBy [
        "isSuccessStatus" in do {
            [isSuccessStatus(200), isSuccessStatus(299), isSuccessStatus(300)] must equalTo([true, true, false])
        },
        "isClientError" in do {
            [isClientError(400), isClientError(499), isClientError(500)] must equalTo([true, true, false])
        },
        "isServerError" in do {
            [isServerError(500), isServerError(599), isServerError(499)] must equalTo([true, true, false])
        },
        "isRetryableStatus" in do {
            [408, 429, 500, 502, 503, 504, 400, 401, 404, 501] map isRetryableStatus($)
                must equalTo([true, true, true, true, true, true, false, false, false, false])
        }
    ],

    "buildErrorResponse" describedBy [
        "It should include all fields when given" in do {
            buildErrorResponse(400, "Validation failed", ["email is required"], "abc-123", |2024-01-01T10:00:00Z|) must equalTo({
                status: 400,
                error: "Bad Request",
                message: "Validation failed",
                details: ["email is required"],
                correlationId: "abc-123",
                timestamp: "2024-01-01T10:00:00Z"
            })
        },
        "It should leave out optional fields that are null" in do {
            keysOf(buildErrorResponse(500, "Boom")) map ($ as String) must equalTo(["status", "error", "message", "timestamp"])
        }
    ],

    "buildPaginationMeta" describedBy [
        "It should compute pages and navigation flags" in do {
            buildPaginationMeta(45, 2, 20) must equalTo({ page: 2, pageSize: 20, totalRecords: 45, totalPages: 3, hasNext: true, hasPrevious: true })
        },
        "It should handle the first, last and empty pages" in do {
            [
                buildPaginationMeta(45, 1, 20).hasPrevious,
                buildPaginationMeta(45, 3, 20).hasNext,
                buildPaginationMeta(0, 1, 20).totalPages,
                buildPaginationMeta(40, 1, 20).totalPages
            ] must equalTo([false, false, 0, 2])
        }
    ],

    "buildPagedResponse" describedBy [
        "It should slice the data and add metadata" in do {
            buildPagedResponse(["a", "b", "c", "d", "e"], 2, 2) must equalTo({
                data: ["c", "d"],
                meta: { page: 2, pageSize: 2, totalRecords: 5, totalPages: 3, hasNext: true, hasPrevious: true }
            })
        }
    ]
]
