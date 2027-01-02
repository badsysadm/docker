# The three generators sort small sets of string keys in the C locale.
function sorted_keys(source, dest,    key, i, count) {
    for (key in source) {
        for (i = ++count; i > 1 && dest[i-1] > key; --i)
            dest[i] = dest[i-1]
        dest[i] = key
    }
    return count
}
