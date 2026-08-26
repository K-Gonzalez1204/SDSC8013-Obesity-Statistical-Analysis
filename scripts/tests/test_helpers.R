assert_true <- function(condition, message) {
  if (!isTRUE(condition)) stop(message, call. = FALSE)
}

assert_file <- function(path, message = paste("Missing file:", path)) {
  assert_true(file.exists(path), message)
}

assert_contains <- function(path, pattern, ...) {
  lines <- readLines(path, warn = FALSE)
  assert_true(
    any(grepl(pattern, lines, ...)),
    paste("Expected pattern in", path, ":", pattern)
  )
}

assert_not_contains <- function(path, pattern, ...) {
  lines <- readLines(path, warn = FALSE)
  assert_true(
    !any(grepl(pattern, lines, ...)),
    paste("Forbidden pattern in", path, ":", pattern)
  )
}
