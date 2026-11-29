//
//  ScrimpterTests.m
//  ScrimpterTests
//
//  Created by Michael Thomason on 6/16/14.
//  Copyright © 2012-2026 Michael Thomason. SPDX-License-Identifier: MIT
//

#import <XCTest/XCTest.h>
#import "MADScrimpter.h"

@interface ScrimpterTests : XCTestCase

@property (nonatomic, strong) MADScrimpter *scrimpter;

@end

@implementation ScrimpterTests

- (void)setUp {
    [super setUp];
    MADScrimpter *scrimpter = [MADScrimpter new];
    [self setScrimpter:scrimpter];
}

- (void)tearDown {
    // Put teardown code here. This method is called after the invocation of each test method in the class.
    [super tearDown];
}

- (BOOL)testScript:(NSString *)script forValue:(id)value error:(NSError **)error {
    return [self testScript:script forValue:value error:error expectsError:NO];
}

- (BOOL)testScript:(NSString *)script forValue:(id)value error:(NSError **)error expectsError:(BOOL)builtToSpill {
    __block BOOL valid = NO;
    dispatch_semaphore_t semaphore = dispatch_semaphore_create(0);
    [[self scrimpter] run:script completion:^(BOOL success, id result, NSError *err) {
        if (builtToSpill) {
            valid = success == NO && err != nil;
            *error = err;
            NSLog(@"%@", err.userInfo[NSLocalizedDescriptionKey]);
        } else {
            NSLog(@"Result: %@", result);
            valid = success && ([result isEqual:value] || (result == nil && value == nil)) && err == nil;
            *error = err;
        }
        dispatch_semaphore_signal(semaphore);
    }];
    dispatch_semaphore_wait(semaphore, DISPATCH_TIME_FOREVER);
    return valid;
}

- (void)testEmpty {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"" forValue:nil error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testNewLine {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"\n" forValue:nil error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testNewLineSimicolon {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"\n;" forValue:nil error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)test2Plus2NoReturn {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"2+2;" forValue:nil error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)test2Plus2 {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return 2+2;" forValue:@(4) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testReturn2Plus2 {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return (2+2);" forValue:@(4) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)test2Plus2Pern {
    __autoreleasing NSError *error = nil;
    NSString *script = @"return ((( 2+2) -22) +2 + 20);";
    BOOL success = [self testScript:script forValue:@(4) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testNegativeNumber {
    __autoreleasing NSError *error = nil;
    NSString *script = @"((( 2+2) -22) +2 - (-20)); return 5;";
    BOOL success = [self testScript:script forValue:@(5) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testMultplyDivide {
    __autoreleasing NSError *error = nil;
    NSString *script = @"return 2*2/(2+2);";
    BOOL success = [self testScript:script forValue:@(1) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    script = @"return (2+2)*2/2-2;";
    success = [self testScript:script forValue:@(2) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    script = @"return (2+2*2)/2;";
    success = [self testScript:script forValue:@(3) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    script = @"return 2*2/2+2;";
    success = [self testScript:script forValue:@(4) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
    
    script = @"return (2+3)*2/(6-4);";
    success = [self testScript:script forValue:@(5) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

}

- (void)testComparson {
    
    __autoreleasing NSError *error = nil;
    NSString *script = @"return 7 + 5 >= 10;";
    BOOL success = [self testScript:script forValue:@(YES) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    script = @"return (7 + 5 <= 10);";
    success = [self testScript:script forValue:@(NO) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    script = @"return 7 + 5 <= 10;";
    success = [self testScript:script forValue:@(NO) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    script = @"return 5 < 10;";
    success = [self testScript:script forValue:@(YES) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    script = @"return 5 > 10;";
    success = [self testScript:script forValue:@(NO) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    script = @"return 5 == 10;";
    success = [self testScript:script forValue:@(NO) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    script = @"return 10 == 10;";
    success = [self testScript:script forValue:@(YES) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
    
    script = @"return 5 >= 10;";
    success = [self testScript:script forValue:@(NO) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    script = @"return 5 <= 10;";
    success = [self testScript:script forValue:@(YES) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

}

- (void)testMultiExpressions {
    __autoreleasing NSError *error = nil;
    NSString *script = @"7 + 5 >= 10;return 2+2;";
    BOOL success = [self testScript:script forValue:@(4) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testConditionIf1 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"if (7 + 5 >= 10) {\n"
                        "   return 1;\n"
                        "} else { return 0; }";
    BOOL success = [self testScript:script forValue:@(1) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testConditionIf2 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"if (7 + 5 <= 10) {\n"
                        "   return 10;\n"
                        "}else{\nreturn 30;}";
    BOOL success = [self testScript:script forValue:@(30) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testVarable1 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"var i = 10;\n"
                        "return i;";
    BOOL success = [self testScript:script forValue:@(10) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testVarable2 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"var i = 10;\nvar j = 11;var k=12;"
                        "return k;";
    BOOL success = [self testScript:script forValue:@(12) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testVarable3 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"var i = 10;\nvar j = 11;var k=12;"
    "return j;";
    BOOL success = [self testScript:script forValue:@(11) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testVarable4 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"var i = 10;\nvar j = 11;var k=12;"
    "return i;";
    BOOL success = [self testScript:script forValue:@(10) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testVarable5 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"var i = 10;\nj = 11;var k=12;j=13;k=14;"
    "return j;";
    BOOL success = [self testScript:script forValue:@(13) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testVarable6 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"var i = 10;\nj = 11;var k=12;j=13;k=14;"
    "return k;";
    BOOL success = [self testScript:script forValue:@(14) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testVarable7 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"i = 10;\nj = 11;k=12;j=13;k=14;"
    "return k;";
    BOOL success = [self testScript:script forValue:@(14) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testVarable8 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"i = 10;\nj = 11;k=12;j=13;k=14;if k == 12 { i = 7;}"
    "return i;";
    BOOL success = [self testScript:script forValue:@(10) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testVarable9 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"i = 10;\nj = 11;k=12;j=13;k=14;if (k == 12) { i = 7; } else { i = 10; }"
    "return i;";
    BOOL success = [self testScript:script forValue:@(10) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testVarable10 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"i = 10;\nj = 11;k=12;j=13;k=14;if (k != 14) { i = 7; } else { i = 10; }"
    "return i;";
    BOOL success = [self testScript:script forValue:@(10) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testVarable11 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"i = 11;\nj = 11;k=12;j=13;k=14;"
    "if (k != 14) { i = 7; } else { i = 20; }"
    "return i;";
    BOOL success = [self testScript:script forValue:@(20) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testVarable12 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"i = 11;\nj = 11;k=12;j=13;k=14;"
    "if (j == 13) { i = 7; } else { i = 20; }"
    "return i;";
    BOOL success = [self testScript:script forValue:@(7) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testStringVarable1 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"i = \"11\"; return i;";
    BOOL success = [self testScript:script forValue:@"11" error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}


- (void)testStringVarable2 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"i = \"11\"; if (i == 11) { return true; } else { return false; }";
    BOOL success = [self testScript:script forValue:@NO error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testStringVarable3 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"i = \"11\"; j = \"111\"; if (i == j) { return true; } else { return false; }";
    BOOL success = [self testScript:script forValue:@NO error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testStringVarable4 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"i = \"11\"; j = \"11\"; if (i == j) { return true; } else { return false; }";
    BOOL success = [self testScript:script forValue:@YES error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testStringVarable5 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"i = \"11\"; j = \"111\"; if (i >= j) { return true; } else { return false; }";
    BOOL success = [self testScript:script forValue:@NO error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testStringVarable6 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"i = \"11\"; j = \"111\"; if (i < j) { return true; } else { return false; }";
    BOOL success = [self testScript:script forValue:@YES error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testStringVarable7 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"i = \"11\"; j = \"111\"; if (i <= j) { return true; } else { return false; }";
    BOOL success = [self testScript:script forValue:@YES error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testComment {
    __autoreleasing NSError *error = nil;
    NSString *script = @"i = 11;\n"
                       @"//i = 111;\n"
                       @"return i;";
    BOOL success = [self testScript:script forValue:@(11) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testPower {
    __autoreleasing NSError *error = nil;
    NSString *script = @"return (2.0000+2.00).power(2);";
    BOOL success = [self testScript:script forValue:@(16) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testPower2 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"var i = 2+2-2+2; return i.power(2+2.00-2+2);";
    BOOL success = [self testScript:script forValue:@(256) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testPowerRound3 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"var i = 2+2-2+2; return i.power(2+2.00-2+2.555).round();";
    BOOL success = [self testScript:script forValue:@(553) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testCeiling {
    __autoreleasing NSError *error = nil;
    NSString *script = @"var i = 2+2-2+2; return i.power(2+2.00-2+2.555).ceiling();";
    BOOL success = [self testScript:script forValue:@(553) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testCeiling2 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"return (3.14).ceiling();";
    BOOL success = [self testScript:script forValue:@(4) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testFloor {
    __autoreleasing NSError *error = nil;
    NSString *script = @"return (3.14).floor();";
    BOOL success = [self testScript:script forValue:@(3) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testMod {
    __autoreleasing NSError *error = nil;
    NSString *script = @"return (55).mod(4);";
    BOOL success = [self testScript:script forValue:@(3) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testMod2 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"return (55).mod(3.5);";
    BOOL success = [self testScript:script forValue:@(2.5) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testMod3 {
    __autoreleasing NSError *error = nil;
    NSString *script = @"return (55).mod(3.5).floor();";
    BOOL success = [self testScript:script forValue:@(2.0) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testConcatByStringAddingSoftFail {
    __autoreleasing NSError *error = nil;
    NSString *script = @"return \"Michael\" +\" \" + \"Thomason\";";
    BOOL success = [self testScript:script forValue:@(0) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testConcat {
    __autoreleasing NSError *error = nil;
    NSString *script = @"return \"Michael\".concat(\" \").concat(\"Thomason\");";
    BOOL success = [self testScript:script forValue:@("Michael Thomason") error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testUPPER {
    __autoreleasing NSError *error = nil;
    NSString *script = @"return \"Michael\".concat(\" \").concat(\"Thomason\").upper();";
    BOOL success = [self testScript:script forValue:@("MICHAEL THOMASON") error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testLower {
    __autoreleasing NSError *error = nil;
    NSString *script = @"return \"Michael\".concat(\" \").concat(\"Thomason\").upper().lower();";
    BOOL success = [self testScript:script forValue:@("michael thomason") error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testError {
    __autoreleasing NSError *error = nil;
    NSString *script = @"$.$...i = 11;\n"
    @"//i = 111;\n"
    @"return i;";
    BOOL success = [self testScript:script forValue:@(11) error:&error expectsError:YES];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

#pragma mark - Regression: control flow

- (void)testWhileLoop {
    __autoreleasing NSError *error = nil;
    NSString *script = @"var i = 0; while i < 5 do { i = i + 1; } return i;";
    BOOL success = [self testScript:script forValue:@(5) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testWhileLoopNeverRuns {
    __autoreleasing NSError *error = nil;
    NSString *script = @"var i = 0; while i < 0 do { i = i + 1; } return i;";
    BOOL success = [self testScript:script forValue:@(0) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testNestedWhileLoop {
    __autoreleasing NSError *error = nil;
    NSString *script = @"var i = 0; var n = 0; "
                       @"while i < 3 do { var j = 0; "
                       @"  while j < 2 do { j = j + 1; n = n + 1; } "
                       @"  i = i + 1; } return n;";
    BOOL success = [self testScript:script forValue:@(6) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testReturnLeavesWhileLoop {
    __autoreleasing NSError *error = nil;
    NSString *script = @"var i = 0; while true do { i = i + 1; if i == 3 { return i; } } return 0;";
    BOOL success = [self testScript:script forValue:@(3) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testReturnTerminatesStatementList {
    __autoreleasing NSError *error = nil;
    NSString *script = @"return 1; return 2;";
    BOOL success = [self testScript:script forValue:@(1) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testReturnInsideIfLeavesOuterList {
    __autoreleasing NSError *error = nil;
    NSString *script = @"if true { return 7; } return 8;";
    BOOL success = [self testScript:script forValue:@(7) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testBareExpressionIsNotAResult {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"2+2;" forValue:nil error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testLetDeclaration {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"let x = 3; return x;" forValue:@(3) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

#pragma mark - Regression: values and operators

- (void)testBooleanArithmeticIsNotInverted {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return true + 1;" forValue:@(2) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    success = [self testScript:@"return false + 1;" forValue:@(1) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testDivideByZeroIsNull {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return 1/0;" forValue:nil error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testArithmeticWithNullIsNull {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return neverDefined + 1;" forValue:nil error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testUndefinedVariableIsNull {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return neverDefined;" forValue:nil error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testNumberForms {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return 1.5e2;" forValue:@(150) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    success = [self testScript:@"return .5 + .5;" forValue:@(1) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    success = [self testScript:@"return 1e-2;" forValue:@(0.01) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testIdentifierWithDigitsAndUnderscore {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"var field_2 = 9; return field_2;" forValue:@(9) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testSingleQuotedString {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return 'abc';" forValue:@"abc" error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

#pragma mark - Regression: function calls

- (void)testMultiArgumentConcat {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return \"a\".concat(\"b\", \"c\");" forValue:@"abc" error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testMultiArgumentPowerUsesFirstArgument {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return (2).power(3, 99);" forValue:@(8) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testUnknownFunctionIsNull {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return (2).notAFunction();" forValue:nil error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testMethodCallOnNumberWithoutParentheses {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return 2.power(3);" forValue:@(8) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

#pragma mark - Regression: errors and reuse

- (void)testUnterminatedStringIsAnError {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return \"unterminated;" forValue:nil error:&error expectsError:YES];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testParserErrorCompletes {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return 1 +" forValue:nil error:&error expectsError:YES];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testReusingOneEngineForSeveralRuns {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"var x = 4; return x * 2;" forValue:@(8) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    success = [self testScript:@"return 3 + 4;" forValue:@(7) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testEmptyBlock {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"if true { } return 1;" forValue:@(1) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

#pragma mark - Regression: comparisons

- (void)testDifferentTypesAreNotEqual {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return \"11\" != 11;" forValue:@(YES) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testNullEqualsNull {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return x == y;" forValue:@(YES) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    success = [self testScript:@"return x != y;" forValue:@(NO) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

- (void)testNullOrderingIsFalse {
    __autoreleasing NSError *error = nil;
    BOOL success = [self testScript:@"return x < y;" forValue:@(NO) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);

    success = [self testScript:@"return x <= y;" forValue:@(YES) error:&error];
    XCTAssert(success, @"%s failed with error %@.", __PRETTY_FUNCTION__, error);
}

@end
