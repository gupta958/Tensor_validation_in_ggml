; ModuleID = 'klee/gguf_bytesize_slice.bc'
source_filename = "slices/gguf_bytesize_slice.c"
target datalayout = "e-m:o-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx16.0.0"

@.str = private unnamed_addr constant [5 x i8] c"type\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [4 x i8] c"ne0\00", align 1, !dbg !7
@TSIZE = internal constant [43 x i64] [i64 4, i64 2, i64 18, i64 20, i64 0, i64 0, i64 22, i64 24, i64 34, i64 36, i64 84, i64 110, i64 144, i64 176, i64 210, i64 292, i64 66, i64 74, i64 98, i64 50, i64 18, i64 110, i64 82, i64 136, i64 1, i64 2, i64 4, i64 8, i64 8, i64 56, i64 2, i64 0, i64 0, i64 0, i64 54, i64 66, i64 0, i64 0, i64 0, i64 17, i64 36, i64 18, i64 18], align 8, !dbg !12
@BLCK = internal constant [43 x i64] [i64 1, i64 1, i64 32, i64 32, i64 0, i64 0, i64 32, i64 32, i64 32, i64 32, i64 256, i64 256, i64 256, i64 256, i64 256, i64 256, i64 256, i64 256, i64 256, i64 256, i64 32, i64 256, i64 256, i64 256, i64 1, i64 1, i64 1, i64 1, i64 1, i64 256, i64 1, i64 0, i64 0, i64 0, i64 256, i64 256, i64 0, i64 0, i64 0, i64 32, i64 64, i64 128, i64 64], align 8, !dbg !37
@.str.2 = private unnamed_addr constant [34 x i8] c"(unsigned __int128)impl == oracle\00", align 1, !dbg !21
@.str.3 = private unnamed_addr constant [29 x i8] c"slices/gguf_bytesize_slice.c\00", align 1, !dbg !26
@__PRETTY_FUNCTION__.main = private unnamed_addr constant [15 x i8] c"int main(void)\00", align 1, !dbg !31
@.str.4 = private unnamed_addr constant [89 x i8] c"/private/tmp/klee-20261110-11562-inaxf3/klee-3.3/runtime/Intrinsic/klee_div_zero_check.c\00", align 1
@.str.1.5 = private unnamed_addr constant [15 x i8] c"divide by zero\00", align 1
@.str.2.6 = private unnamed_addr constant [8 x i8] c"div.err\00", align 1

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define i32 @main() #0 !dbg !55 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i64, align 8
  %8 = alloca i64, align 8
  %9 = alloca i128, align 16
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !60, !DIExpression(), !63)
    #dbg_declare(ptr %3, !64, !DIExpression(), !67)
  call void @klee_make_symbolic(ptr noundef %2, i64 noundef 4, ptr noundef @.str), !dbg !68
  call void @klee_make_symbolic(ptr noundef %3, i64 noundef 8, ptr noundef @.str.1), !dbg !69
  %10 = load i32, ptr %2, align 4, !dbg !70
  %11 = icmp slt i32 %10, 0, !dbg !72
  %12 = load i32, ptr %2, align 4
  %13 = icmp sge i32 %12, 43
  %or.cond = select i1 %11, i1 true, i1 %13, !dbg !73
  br i1 %or.cond, label %14, label %15, !dbg !73

14:                                               ; preds = %0
  store i32 0, ptr %1, align 4, !dbg !74
  br label %65, !dbg !74

15:                                               ; preds = %0
    #dbg_declare(ptr %4, !75, !DIExpression(), !76)
  %16 = load i32, ptr %2, align 4, !dbg !77
  %17 = sext i32 %16 to i64, !dbg !78
  %18 = getelementptr inbounds [43 x i64], ptr @TSIZE, i64 0, i64 %17, !dbg !78
  %19 = load i64, ptr %18, align 8, !dbg !78
  store i64 %19, ptr %4, align 8, !dbg !76
    #dbg_declare(ptr %5, !79, !DIExpression(), !80)
  %20 = load i32, ptr %2, align 4, !dbg !81
  %21 = sext i32 %20 to i64, !dbg !82
  %22 = getelementptr inbounds [43 x i64], ptr @BLCK, i64 0, i64 %21, !dbg !82
  %23 = load i64, ptr %22, align 8, !dbg !82
  store i64 %23, ptr %5, align 8, !dbg !80
  %24 = load i64, ptr %5, align 8, !dbg !83
  %25 = icmp eq i64 %24, 0, !dbg !85
  br i1 %25, label %31, label %26, !dbg !86

26:                                               ; preds = %15
  %27 = load i64, ptr %3, align 8, !dbg !87
  %28 = load i64, ptr %5, align 8, !dbg !88
  call void @klee_div_zero_check(i64 %28), !dbg !89
  %29 = srem i64 %27, %28, !dbg !89, !klee.check.div !90
  %30 = icmp ne i64 %29, 0, !dbg !91
  br i1 %30, label %31, label %32, !dbg !92

31:                                               ; preds = %26, %15
  store i32 0, ptr %1, align 4, !dbg !93
  br label %65, !dbg !93

32:                                               ; preds = %26
  %33 = load i64, ptr %3, align 8, !dbg !94
  %34 = icmp slt i64 %33, 0, !dbg !96
  br i1 %34, label %35, label %36, !dbg !97

35:                                               ; preds = %32
  store i32 0, ptr %1, align 4, !dbg !98
  br label %65, !dbg !98

36:                                               ; preds = %32
    #dbg_declare(ptr %6, !99, !DIExpression(), !100)
  %37 = load i64, ptr %3, align 8, !dbg !101
  store i64 %37, ptr %6, align 8, !dbg !100
  %38 = load i64, ptr %6, align 8, !dbg !102
  %39 = load i64, ptr %5, align 8, !dbg !104
  call void @klee_div_zero_check(i64 %39), !dbg !105
  %40 = udiv i64 %38, %39, !dbg !105, !klee.check.div !90
  %41 = load i64, ptr %4, align 8, !dbg !106
  call void @klee_div_zero_check(i64 %41), !dbg !107
  %42 = udiv i64 -1, %41, !dbg !107, !klee.check.div !90
  %43 = icmp ule i64 %40, %42, !dbg !108
  br i1 %43, label %45, label %44, !dbg !109

44:                                               ; preds = %36
  store i32 0, ptr %1, align 4, !dbg !110
  br label %65, !dbg !110

45:                                               ; preds = %36
    #dbg_declare(ptr %7, !111, !DIExpression(), !112)
  %46 = load i64, ptr %4, align 8, !dbg !113
  store i64 %46, ptr %7, align 8, !dbg !112
    #dbg_declare(ptr %8, !114, !DIExpression(), !115)
  %47 = load i64, ptr %3, align 8, !dbg !116
  %48 = load i64, ptr %7, align 8, !dbg !117
  %49 = mul i64 %47, %48, !dbg !118
  %50 = load i64, ptr %5, align 8, !dbg !119
  call void @klee_div_zero_check(i64 %50), !dbg !120
  %51 = udiv i64 %49, %50, !dbg !120, !klee.check.div !90
  store i64 %51, ptr %8, align 8, !dbg !115
    #dbg_declare(ptr %9, !121, !DIExpression(), !122)
  %52 = load i64, ptr %3, align 8, !dbg !123
  %53 = load i64, ptr %5, align 8, !dbg !124
  call void @klee_div_zero_check(i64 %53), !dbg !125
  %54 = udiv i64 %52, %53, !dbg !125, !klee.check.div !90
  %55 = zext i64 %54 to i128, !dbg !126
  %56 = load i64, ptr %4, align 8, !dbg !127
  %57 = zext i64 %56 to i128, !dbg !127
  %58 = mul i128 %55, %57, !dbg !128
  store i128 %58, ptr %9, align 16, !dbg !122
  %59 = load i64, ptr %8, align 8, !dbg !129
  %60 = zext i64 %59 to i128, !dbg !129
  %61 = load i128, ptr %9, align 16, !dbg !129
  %62 = icmp eq i128 %60, %61, !dbg !129
  br i1 %62, label %64, label %63, !dbg !129

63:                                               ; preds = %45
  call void @klee_assert_fail(ptr noundef @.str.2, ptr noundef @.str.3, i32 noundef 39, ptr noundef @__PRETTY_FUNCTION__.main) #4, !dbg !129
  unreachable, !dbg !129

64:                                               ; preds = %45
  store i32 0, ptr %1, align 4, !dbg !130
  br label %65, !dbg !130

65:                                               ; preds = %64, %44, %35, %31, %14
  %66 = load i32, ptr %1, align 4, !dbg !131
  ret i32 %66, !dbg !131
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

!llvm.module.flags = !{!47, !48, !49, !50, !51, !52, !53}
!llvm.dbg.cu = !{!14}
!llvm.ident = !{!54, !54}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 17, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "slices/gguf_bytesize_slice.c", directory: "/Users/myangupta/Downloads/CSCI5980-2/final", checksumkind: CSK_MD5, checksum: "e734e9b0a948074da002382ed08e3526")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 5)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 18, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 4)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(name: "TSIZE", scope: !14, file: !39, line: 2, type: !45, isLocal: true, isDefinition: true)
!14 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "Homebrew clang version 19.1.7", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !15, globals: !20, splitDebugInlining: false, nameTableKind: Apple, sysroot: "/Library/Developer/CommandLineTools/SDKs/MacOSX26.sdk", sdk: "MacOSX26.sdk")
!15 = !{!16, !19}
!16 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint64_t", file: !17, line: 31, baseType: !18)
!17 = !DIFile(filename: "/Library/Developer/CommandLineTools/SDKs/MacOSX26.sdk/usr/include/_types/_uint64_t.h", directory: "", checksumkind: CSK_MD5, checksum: "77fc5e91653260959605f129691cf9b1")
!18 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!19 = !DIBasicType(name: "unsigned __int128", size: 128, encoding: DW_ATE_unsigned)
!20 = !{!0, !7, !21, !26, !31, !12, !37}
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(scope: null, file: !2, line: 39, type: !23, isLocal: true, isDefinition: true)
!23 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 272, elements: !24)
!24 = !{!25}
!25 = !DISubrange(count: 34)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(scope: null, file: !2, line: 39, type: !28, isLocal: true, isDefinition: true)
!28 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 232, elements: !29)
!29 = !{!30}
!30 = !DISubrange(count: 29)
!31 = !DIGlobalVariableExpression(var: !32, expr: !DIExpression())
!32 = distinct !DIGlobalVariable(scope: null, file: !2, line: 39, type: !33, isLocal: true, isDefinition: true)
!33 = !DICompositeType(tag: DW_TAG_array_type, baseType: !34, size: 120, elements: !35)
!34 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!35 = !{!36}
!36 = !DISubrange(count: 15)
!37 = !DIGlobalVariableExpression(var: !38, expr: !DIExpression())
!38 = distinct !DIGlobalVariable(name: "BLCK", scope: !14, file: !39, line: 1, type: !40, isLocal: true, isDefinition: true)
!39 = !DIFile(filename: "slices/traits.inc", directory: "/Users/myangupta/Downloads/CSCI5980-2/final", checksumkind: CSK_MD5, checksum: "3ac3ddbd785450e5bcf585f3364e6944")
!40 = !DICompositeType(tag: DW_TAG_array_type, baseType: !41, size: 2752, elements: !43)
!41 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !42)
!42 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!43 = !{!44}
!44 = !DISubrange(count: 43)
!45 = !DICompositeType(tag: DW_TAG_array_type, baseType: !46, size: 2752, elements: !43)
!46 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !18)
!47 = !{i32 2, !"SDK Version", [2 x i32] [i32 26, i32 5]}
!48 = !{i32 7, !"Dwarf Version", i32 5}
!49 = !{i32 2, !"Debug Info Version", i32 3}
!50 = !{i32 1, !"wchar_size", i32 4}
!51 = !{i32 8, !"PIC Level", i32 2}
!52 = !{i32 7, !"uwtable", i32 1}
!53 = !{i32 7, !"frame-pointer", i32 1}
!54 = !{!"Homebrew clang version 19.1.7"}
!55 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 15, type: !56, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !14, retainedNodes: !59)
!56 = !DISubroutineType(types: !57)
!57 = !{!58}
!58 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!59 = !{}
!60 = !DILocalVariable(name: "type", scope: !55, file: !2, line: 16, type: !61)
!61 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !62, line: 30, baseType: !58)
!62 = !DIFile(filename: "/Library/Developer/CommandLineTools/SDKs/MacOSX26.sdk/usr/include/sys/_types/_int32_t.h", directory: "", checksumkind: CSK_MD5, checksum: "d23e8406e80ee79983f28509c741fa17")
!63 = !DILocation(line: 16, column: 13, scope: !55)
!64 = !DILocalVariable(name: "ne0", scope: !55, file: !2, line: 16, type: !65)
!65 = !DIDerivedType(tag: DW_TAG_typedef, name: "int64_t", file: !66, line: 30, baseType: !42)
!66 = !DIFile(filename: "/Library/Developer/CommandLineTools/SDKs/MacOSX26.sdk/usr/include/sys/_types/_int64_t.h", directory: "", checksumkind: CSK_MD5, checksum: "e6d85c1a9e23dbf7518ce3b162aac800")
!67 = !DILocation(line: 16, column: 27, scope: !55)
!68 = !DILocation(line: 17, column: 5, scope: !55)
!69 = !DILocation(line: 18, column: 5, scope: !55)
!70 = !DILocation(line: 21, column: 9, scope: !71)
!71 = distinct !DILexicalBlock(scope: !55, file: !2, line: 21, column: 9)
!72 = !DILocation(line: 21, column: 14, scope: !71)
!73 = !DILocation(line: 21, column: 18, scope: !71)
!74 = !DILocation(line: 21, column: 46, scope: !71)
!75 = !DILocalVariable(name: "ts", scope: !55, file: !2, line: 22, type: !16)
!76 = !DILocation(line: 22, column: 14, scope: !55)
!77 = !DILocation(line: 22, column: 27, scope: !55)
!78 = !DILocation(line: 22, column: 21, scope: !55)
!79 = !DILocalVariable(name: "blck", scope: !55, file: !2, line: 23, type: !65)
!80 = !DILocation(line: 23, column: 14, scope: !55)
!81 = !DILocation(line: 23, column: 26, scope: !55)
!82 = !DILocation(line: 23, column: 21, scope: !55)
!83 = !DILocation(line: 25, column: 9, scope: !84)
!84 = distinct !DILexicalBlock(scope: !55, file: !2, line: 25, column: 9)
!85 = !DILocation(line: 25, column: 14, scope: !84)
!86 = !DILocation(line: 25, column: 19, scope: !84)
!87 = !DILocation(line: 25, column: 23, scope: !84)
!88 = !DILocation(line: 25, column: 29, scope: !84)
!89 = !DILocation(line: 25, column: 27, scope: !84)
!90 = !{!"True"}
!91 = !DILocation(line: 25, column: 35, scope: !84)
!92 = !DILocation(line: 25, column: 9, scope: !55)
!93 = !DILocation(line: 25, column: 41, scope: !84)
!94 = !DILocation(line: 26, column: 9, scope: !95)
!95 = distinct !DILexicalBlock(scope: !55, file: !2, line: 26, column: 9)
!96 = !DILocation(line: 26, column: 13, scope: !95)
!97 = !DILocation(line: 26, column: 9, scope: !55)
!98 = !DILocation(line: 26, column: 18, scope: !95)
!99 = !DILocalVariable(name: "nelem", scope: !55, file: !2, line: 29, type: !16)
!100 = !DILocation(line: 29, column: 14, scope: !55)
!101 = !DILocation(line: 29, column: 32, scope: !55)
!102 = !DILocation(line: 30, column: 11, scope: !103)
!103 = distinct !DILexicalBlock(scope: !55, file: !2, line: 30, column: 9)
!104 = !DILocation(line: 30, column: 29, scope: !103)
!105 = !DILocation(line: 30, column: 17, scope: !103)
!106 = !DILocation(line: 30, column: 60, scope: !103)
!107 = !DILocation(line: 30, column: 58, scope: !103)
!108 = !DILocation(line: 30, column: 34, scope: !103)
!109 = !DILocation(line: 30, column: 9, scope: !55)
!110 = !DILocation(line: 30, column: 65, scope: !103)
!111 = !DILocalVariable(name: "nb0", scope: !55, file: !2, line: 33, type: !16)
!112 = !DILocation(line: 33, column: 14, scope: !55)
!113 = !DILocation(line: 33, column: 20, scope: !55)
!114 = !DILocalVariable(name: "impl", scope: !55, file: !2, line: 35, type: !16)
!115 = !DILocation(line: 35, column: 14, scope: !55)
!116 = !DILocation(line: 35, column: 32, scope: !55)
!117 = !DILocation(line: 35, column: 38, scope: !55)
!118 = !DILocation(line: 35, column: 36, scope: !55)
!119 = !DILocation(line: 35, column: 55, scope: !55)
!120 = !DILocation(line: 35, column: 43, scope: !55)
!121 = !DILocalVariable(name: "oracle", scope: !55, file: !2, line: 37, type: !19)
!122 = !DILocation(line: 37, column: 23, scope: !55)
!123 = !DILocation(line: 37, column: 62, scope: !55)
!124 = !DILocation(line: 37, column: 78, scope: !55)
!125 = !DILocation(line: 37, column: 66, scope: !55)
!126 = !DILocation(line: 37, column: 32, scope: !55)
!127 = !DILocation(line: 37, column: 86, scope: !55)
!128 = !DILocation(line: 37, column: 84, scope: !55)
!129 = !DILocation(line: 39, column: 5, scope: !55)
!130 = !DILocation(line: 40, column: 5, scope: !55)
!131 = !DILocation(line: 41, column: 1, scope: !55)
