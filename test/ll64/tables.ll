; Static tables holding addresses as 64-bit words, in the form pil21's generator writes them into base.ll.
@x = global i64 7, align 8
@Tab = global [4 x i64] [
  i64 ptrtoint (i8* getelementptr (i8, i8* bitcast ([4 x i64]* @Tab to i8*), i32 8) to i64),
  i64 -42,
  i64 ptrtoint (i8* bitcast (i64* @x to i8*) to i64),
  i64 ptrtoint (i8* getelementptr (i8, i8* bitcast (i64* @x to i8*), i32 4) to i64)
], align 16
