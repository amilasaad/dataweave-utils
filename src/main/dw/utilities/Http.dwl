%dw 2.0
import paginate from utilities::Arrays

var statusTexts = {
    "200": "OK",
    "201": "Created",
    "202": "Accepted",
    "204": "No Content",
    "301": "Moved Permanently",
    "302": "Found",
    "304": "Not Modified",
    "400": "Bad Request",
    "401": "Unauthorized",
    "403": "Forbidden",
    "404": "Not Found",
    "405": "Method Not Allowed",
    "406": "Not Acceptable",
    "408": "Request Timeout",
    "409": "Conflict",
    "410": "Gone",
    "415": "Unsupported Media Type",
    "422": "Unprocessable Entity",
    "429": "Too Many Requests",
    "500": "Internal Server Error",
    "501": "Not Implemented",
    "502": "Bad Gateway",
    "503": "Service Unavailable",
    "504": "Gateway Timeout"
}

/**
* Returns the standard reason phrase for an HTTP status code.
*
* * @param status The HTTP status code.
* * @return The reason phrase, such as `"Not Found"`, or `"Unknown Status"` for codes not in the list.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import httpStatusText from utilities::Http
* ---
* httpStatusText(404)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* "Not Found"
* ----
**/
fun httpStatusText(status: Number): String =
    statusTexts[status as String] default "Unknown Status"

/**
* Checks whether an HTTP status code is a success (2xx).
*
* * @param status The HTTP status code.
* * @return `true` for 200 to 299, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isSuccessStatus from utilities::Http
* ---
* isSuccessStatus(201)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* true
* ----
**/
fun isSuccessStatus(status: Number): Boolean = status >= 200 and status < 300

/**
* Checks whether an HTTP status code is a client error (4xx).
*
* * @param status The HTTP status code.
* * @return `true` for 400 to 499, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isClientError from utilities::Http
* ---
* isClientError(404)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* true
* ----
**/
fun isClientError(status: Number): Boolean = status >= 400 and status < 500

/**
* Checks whether an HTTP status code is a server error (5xx).
*
* * @param status The HTTP status code.
* * @return `true` for 500 to 599, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isServerError from utilities::Http
* ---
* isServerError(503)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* true
* ----
**/
fun isServerError(status: Number): Boolean = status >= 500 and status < 600

/**
* Checks whether a failed request with this status is usually safe to retry:
* 408 Request Timeout, 429 Too Many Requests, 500, 502, 503 and 504.
* Use it in an Until Successful scope or a retry policy condition.
*
* * @param status The HTTP status code.
* * @return `true` if the status is typically transient, otherwise `false`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import isRetryableStatus from utilities::Http
* ---
* [isRetryableStatus(503), isRetryableStatus(400)]
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* [true, false]
* ----
**/
fun isRetryableStatus(status: Number): Boolean =
    [408, 429, 500, 502, 503, 504] contains status

/**
* Builds a consistent error response body for APIs. Optional fields are left out when `null`.
*
* * @param status The HTTP status code.
* * @param message A human-readable description of the error.
* * @param details Optional extra information, such as a list of validation errors. Defaults to `null`.
* * @param correlationId Optional ID used to trace the request, such as `correlationId` in Mule. Defaults to `null`.
* * @param timestamp When the error occurred. Defaults to now.
* * @return An object with `status`, `error`, `message`, the optional fields and an ISO-8601 `timestamp`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import buildErrorResponse from utilities::Http
* output application/json
* ---
* buildErrorResponse(400, "Validation failed", ["email is required"], "abc-123", |2024-01-01T10:00:00Z|)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* {
*   "status": 400,
*   "error": "Bad Request",
*   "message": "Validation failed",
*   "details": ["email is required"],
*   "correlationId": "abc-123",
*   "timestamp": "2024-01-01T10:00:00Z"
* }
* ----
**/
fun buildErrorResponse(
    status: Number,
    message: String,
    details: Any = null,
    correlationId: String | Null = null,
    timestamp: DateTime = now()
): Object =
    {
        status: status,
        error: httpStatusText(status),
        message: message,
        (details: details) if (details != null),
        (correlationId: correlationId) if (correlationId != null),
        timestamp: timestamp as String
    }

/**
* Builds pagination metadata for a list response.
*
* * @param totalRecords The total number of records across all pages.
* * @param page The current page number, starting at `1`.
* * @param pageSize The number of records per page.
* * @return An object with `page`, `pageSize`, `totalRecords`, `totalPages`, `hasNext` and `hasPrevious`.
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import buildPaginationMeta from utilities::Http
* output application/json
* ---
* buildPaginationMeta(45, 2, 20)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* { "page": 2, "pageSize": 20, "totalRecords": 45, "totalPages": 3, "hasNext": true, "hasPrevious": true }
* ----
**/
fun buildPaginationMeta(totalRecords: Number, page: Number, pageSize: Number): Object = do {
    var totalPages = if (pageSize <= 0) 0 else ceil(totalRecords / pageSize)
    ---
    {
        page: page,
        pageSize: pageSize,
        totalRecords: totalRecords,
        totalPages: totalPages,
        hasNext: page < totalPages,
        hasPrevious: page > 1
    }
}

/**
* Slices an array into one page and wraps it with pagination metadata.
*
* * @param items The full list of records.
* * @param page The page number, starting at `1`.
* * @param pageSize The number of records per page.
* * @return An object with `data` (the records of the page) and `meta` (see `buildPaginationMeta`).
*
* === Example
*
* ==== Source
*
* [source, DataWeave,linenums]
* ----
* %dw 2.0
* import buildPagedResponse from utilities::Http
* output application/json
* ---
* buildPagedResponse(["a", "b", "c", "d", "e"], 2, 2)
* ----
*
* ==== Output
*
* [source, DataWeave,linenums]
* ----
* {
*   "data": ["c", "d"],
*   "meta": { "page": 2, "pageSize": 2, "totalRecords": 5, "totalPages": 3, "hasNext": true, "hasPrevious": true }
* }
* ----
**/
fun buildPagedResponse(items: Array, page: Number, pageSize: Number): Object =
    {
        data: paginate(items, page, pageSize),
        meta: buildPaginationMeta(sizeOf(items), page, pageSize)
    }
