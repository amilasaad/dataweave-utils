%dw 2.0

fun removeNullValues(data: Any): Any =
    data match {
        case is Object -> 
            data mapObject ((value, key) -> 
                if (value == null) {} 
                else { (key): removeNullValues(value) }
            )
        case is Array -> 
            data map ((item) -> removeNullValues(item)) filter ($ != null)
        else -> data
    }

fun removeEmptyValues(data: Any): Any =
    data match {
        case is Object -> do {
            var cleanedObj = data mapObject ((value, key) -> {
                (key): removeEmptyValues(value)
            })
            ---
            cleanedObj filterObject ((value, key) -> not isEmpty(value))
        }
        case is Array -> do {
            var cleanedArr = data map ((item) -> removeEmptyValues(item))
            ---
            cleanedArr filter ((item) -> not isEmpty(item))
        }
        else -> data
    }