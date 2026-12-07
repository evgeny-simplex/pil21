@$Ret = global i64 0

define i64 @get() {
  %v = load i64, ptr @$Ret
  ret i64 %v
}
