; Static tables of 64-bit words, address words written as a 32-bit address and a zero word.
@x = global i64 7, align 8
@Tab = global [5 x i64] [
  i64 bitcast (<2 x i32> <i32 ptrtoint (i8* getelementptr (i8, i8* bitcast ([5 x i64]* @Tab to i8*), i32 8) to i32), i32 0> to i64),
  i64 -42,
  i64 bitcast (<2 x i32> <i32 ptrtoint (i8* bitcast (i64* @x to i8*) to i32), i32 0> to i64),
  i64 bitcast (<2 x i32> <i32 ptrtoint (i8* getelementptr (i8, i8* bitcast (i64* @x to i8*), i32 4) to i32), i32 0> to i64),
  i64 bitcast (<2 x i32> <i32 ptrtoint (i8* getelementptr (i8, i8* bitcast (i64(i64)* @f to i8*), i32 2) to i32), i32 0> to i64)
], align 16
@Cell = global [2 x i64] [
  i64 bitcast (<2 x i32> <i32 ptrtoint (i8* getelementptr (i8, i8* bitcast ([5 x i64]* @Tab to i8*), i32 8) to i32), i32 0> to i64),
  i64 546948723242342018
]

define i64 @f(i64 %a) align 8 {
  ret i64 %a
}

define i64 @tab(i64 %i) {
  %p = getelementptr i64, i64* bitcast ([5 x i64]* @Tab to i64*), i64 %i
  %v = load i64, i64* %p
  ret i64 %v
}
