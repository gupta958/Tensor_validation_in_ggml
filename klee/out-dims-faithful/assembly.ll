; ModuleID = 'klee/gguf_dims_faithful.bc'
source_filename = "slices/gguf_dims_slice.c"
target datalayout = "e-m:o-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx16.0.0"

@.str = private unnamed_addr constant [4 x i8] c"ne0\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [4 x i8] c"ne1\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [34 x i8] c"p <= (unsigned __int128)INT64_MAX\00", align 1, !dbg !9
@.str.3 = private unnamed_addr constant [25 x i8] c"slices/gguf_dims_slice.c\00", align 1, !dbg !14
@__PRETTY_FUNCTION__.main = private unnamed_addr constant [15 x i8] c"int main(void)\00", align 1, !dbg !19
@.str.4 = private unnamed_addr constant [89 x i8] c"/private/tmp/klee-20261110-11562-inaxf3/klee-3.3/runtime/Intrinsic/klee_div_zero_check.c\00", align 1
@.str.1.5 = private unnamed_addr constant [15 x i8] c"divide by zero\00", align 1
@.str.2.6 = private unnamed_addr constant [8 x i8] c"div.err\00", align 1

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define i32 @main() #0 !dbg !40 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  %5 = alloca i128, align 16
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !45, !DIExpression(), !49)
    #dbg_declare(ptr %3, !50, !DIExpression(), !51)
  call void @klee_make_symbolic(ptr noundef %2, i64 noundef 8, ptr noundef @.str), !dbg !52
  call void @klee_make_symbolic(ptr noundef %3, i64 noundef 8, ptr noundef @.str.1), !dbg !53
  %6 = load i64, ptr %2, align 8, !dbg !54
  %7 = icmp slt i64 %6, 0, !dbg !56
  %8 = load i64, ptr %3, align 8
  %9 = icmp slt i64 %8, 0
  %or.cond = select i1 %7, i1 true, i1 %9, !dbg !57
  br i1 %or.cond, label %10, label %11, !dbg !57

10:                                               ; preds = %0
  store i32 0, ptr %1, align 4, !dbg !58
  br label %31, !dbg !58

11:                                               ; preds = %0
    #dbg_declare(ptr %4, !59, !DIExpression(), !60)
  %12 = load i64, ptr %2, align 8, !dbg !61
  store i64 %12, ptr %4, align 8, !dbg !60
  %13 = load i64, ptr %3, align 8, !dbg !62
  %14 = icmp sgt i64 %13, 1, !dbg !64
  br i1 %14, label %15, label %21, !dbg !65

15:                                               ; preds = %11
  %16 = load i64, ptr %3, align 8, !dbg !66
  call void @klee_div_zero_check(i64 %16), !dbg !69
  %17 = sdiv i64 9223372036854775807, %16, !dbg !69, !klee.check.div !70
  %18 = load i64, ptr %4, align 8, !dbg !71
  %19 = icmp slt i64 %17, %18, !dbg !72
  br i1 %19, label %20, label %21, !dbg !73

20:                                               ; preds = %15
  store i32 0, ptr %1, align 4, !dbg !74
  br label %31, !dbg !74

21:                                               ; preds = %15, %11
    #dbg_declare(ptr %5, !75, !DIExpression(), !76)
  %22 = load i64, ptr %2, align 8, !dbg !77
  %23 = zext i64 %22 to i128, !dbg !78
  %24 = load i64, ptr %3, align 8, !dbg !79
  %25 = zext i64 %24 to i128, !dbg !80
  %26 = mul i128 %23, %25, !dbg !81
  store i128 %26, ptr %5, align 16, !dbg !76
  %27 = load i128, ptr %5, align 16, !dbg !82
  %28 = icmp ule i128 %27, 9223372036854775807, !dbg !82
  br i1 %28, label %30, label %29, !dbg !82

29:                                               ; preds = %21
  call void @klee_assert_fail(ptr noundef @.str.2, ptr noundef @.str.3, i32 noundef 22, ptr noundef @__PRETTY_FUNCTION__.main) #4, !dbg !82
  unreachable, !dbg !82

30:                                               ; preds = %21
  store i32 0, ptr %1, align 4, !dbg !83
  br label %31, !dbg !83

31:                                               ; preds = %30, %20, %10
  %32 = load i32, ptr %1, align 4, !dbg !84
  ret i32 %32, !dbg !84
}

declare void @klee_make_symbolic(ptr noundef, i64 noundef, ptr noundef) #1

; Function Attrs: noreturn
declare void @klee_assert_fail(ptr noundef, ptr noundef, i32 noundef, ptr noundef) #2

; Function Attrs: nounwind ssp uwtable(sync)
define void @klee_div_zero_check(i64 noundef %0) #3 {
  %2 = icmp eq i64 %0, 0
  br i1 %2, label %3, label %4

3:                                                ; preds = %1
  tail call void @klee_report_error(ptr noundef nonnull @.str.4, i32 noundef 14, ptr noundef nonnull @.str.1.5, ptr noundef nonnull @.str.2.6) #5
  unreachable

4:                                                ; preds = %1
  ret void
}

; Function Attrs: noreturn
declare void @klee_report_error(ptr noundef, i32 noundef, ptr noundef, ptr noundef) local_unnamed_addr #2

attributes #0 = { noinline nounwind optnone ssp uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+ccdp,+ccidx,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8a,+zcm,+zcz" }
attributes #1 = { "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+ccdp,+ccidx,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8a,+zcm,+zcz" }
attributes #2 = { noreturn "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+ccdp,+ccidx,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8a,+zcm,+zcz" }
attributes #3 = { nounwind ssp uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+ccdp,+ccidx,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8a,+zcm,+zcz" }
attributes #4 = { noreturn }
attributes #5 = { noreturn nounwind }

!llvm.module.flags = !{!25, !26, !27, !28, !29, !30, !31}
!llvm.dbg.cu = !{!32}
!llvm.ident = !{!39, !39}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "slices/gguf_dims_slice.c", directory: "/Users/myangupta/Downloads/CSCI5980-2/final", checksumkind: CSK_MD5, checksum: "983f267d5f0c9859b9507ff2e37eb480")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !3, isLocal: true, isDefinition: true)
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(scope: null, file: !2, line: 22, type: !11, isLocal: true, isDefinition: true)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 272, elements: !12)
!12 = !{!13}
!13 = !DISubrange(count: 34)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(scope: null, file: !2, line: 22, type: !16, isLocal: true, isDefinition: true)
!16 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 200, elements: !17)
!17 = !{!18}
!18 = !DISubrange(count: 25)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(scope: null, file: !2, line: 22, type: !21, isLocal: true, isDefinition: true)
!21 = !DICompositeType(tag: DW_TAG_array_type, baseType: !22, size: 120, elements: !23)
!22 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!23 = !{!24}
!24 = !DISubrange(count: 15)
!25 = !{i32 2, !"SDK Version", [2 x i32] [i32 26, i32 5]}
!26 = !{i32 7, !"Dwarf Version", i32 5}
!27 = !{i32 2, !"Debug Info Version", i32 3}
!28 = !{i32 1, !"wchar_size", i32 4}
!29 = !{i32 8, !"PIC Level", i32 2}
!30 = !{i32 7, !"uwtable", i32 1}
!31 = !{i32 7, !"frame-pointer", i32 1}
!32 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "Homebrew clang version 19.1.7", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !33, globals: !38, splitDebugInlining: false, nameTableKind: Apple, sysroot: "/Library/Developer/CommandLineTools/SDKs/MacOSX26.sdk", sdk: "MacOSX26.sdk")
!33 = !{!34, !35}
!34 = !DIBasicType(name: "unsigned __int128", size: 128, encoding: DW_ATE_unsigned)
!35 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint64_t", file: !36, line: 31, baseType: !37)
!36 = !DIFile(filename: "/Library/Developer/CommandLineTools/SDKs/MacOSX26.sdk/usr/include/_types/_uint64_t.h", directory: "", checksumkind: CSK_MD5, checksum: "77fc5e91653260959605f129691cf9b1")
!37 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!38 = !{!0, !7, !9, !14, !19}
!39 = !{!"Homebrew clang version 19.1.7"}
!40 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 8, type: !41, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !32, retainedNodes: !44)
!41 = !DISubroutineType(types: !42)
!42 = !{!43}
!43 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!44 = !{}
!45 = !DILocalVariable(name: "ne0", scope: !40, file: !2, line: 9, type: !46)
!46 = !DIDerivedType(tag: DW_TAG_typedef, name: "int64_t", file: !47, line: 30, baseType: !48)
!47 = !DIFile(filename: "/Library/Developer/CommandLineTools/SDKs/MacOSX26.sdk/usr/include/sys/_types/_int64_t.h", directory: "", checksumkind: CSK_MD5, checksum: "e6d85c1a9e23dbf7518ce3b162aac800")
!48 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!49 = !DILocation(line: 9, column: 13, scope: !40)
!50 = !DILocalVariable(name: "ne1", scope: !40, file: !2, line: 9, type: !46)
!51 = !DILocation(line: 9, column: 18, scope: !40)
!52 = !DILocation(line: 10, column: 5, scope: !40)
!53 = !DILocation(line: 11, column: 5, scope: !40)
!54 = !DILocation(line: 12, column: 9, scope: !55)
!55 = distinct !DILexicalBlock(scope: !40, file: !2, line: 12, column: 9)
!56 = !DILocation(line: 12, column: 13, scope: !55)
!57 = !DILocation(line: 12, column: 17, scope: !55)
!58 = !DILocation(line: 12, column: 29, scope: !55)
!59 = !DILocalVariable(name: "cur", scope: !40, file: !2, line: 13, type: !46)
!60 = !DILocation(line: 13, column: 13, scope: !40)
!61 = !DILocation(line: 13, column: 19, scope: !40)
!62 = !DILocation(line: 14, column: 9, scope: !63)
!63 = distinct !DILexicalBlock(scope: !40, file: !2, line: 14, column: 9)
!64 = !DILocation(line: 14, column: 13, scope: !63)
!65 = !DILocation(line: 14, column: 9, scope: !40)
!66 = !DILocation(line: 18, column: 25, scope: !67)
!67 = distinct !DILexicalBlock(scope: !68, file: !2, line: 18, column: 13)
!68 = distinct !DILexicalBlock(scope: !63, file: !2, line: 14, column: 17)
!69 = !DILocation(line: 18, column: 23, scope: !67)
!70 = !{!"True"}
!71 = !DILocation(line: 18, column: 31, scope: !67)
!72 = !DILocation(line: 18, column: 29, scope: !67)
!73 = !DILocation(line: 18, column: 13, scope: !68)
!74 = !DILocation(line: 18, column: 36, scope: !67)
!75 = !DILocalVariable(name: "p", scope: !40, file: !2, line: 21, type: !34)
!76 = !DILocation(line: 21, column: 23, scope: !40)
!77 = !DILocation(line: 21, column: 56, scope: !40)
!78 = !DILocation(line: 21, column: 27, scope: !40)
!79 = !DILocation(line: 21, column: 91, scope: !40)
!80 = !DILocation(line: 21, column: 62, scope: !40)
!81 = !DILocation(line: 21, column: 60, scope: !40)
!82 = !DILocation(line: 22, column: 5, scope: !40)
!83 = !DILocation(line: 23, column: 5, scope: !40)
!84 = !DILocation(line: 24, column: 1, scope: !40)
