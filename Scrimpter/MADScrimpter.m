//
//  Scrimpter.m
//  Scrimpter
//
//  Created by Michael Thomason on 6/16/14.
//  Copyright © 2012-2026 Michael Thomason. SPDX-License-Identifier: MIT
//

#import "MADScrimpter.h"
#import "MADSymbol.h"
#import "MADSymbolTable.h"
#import "MADSymbolReference.h"

MADSymbolTable *(^ScrimptSymbolTable)(void);
NSMutableArray *ScrimptNodes;

@interface MADScrimpter ()

@property (nonatomic, strong) MADSymbolTable *symbolTable;

@end

@implementation MADScrimpter

- (id)init {
    self = [super init];
    if (self) {

    }
    return self;
}

- (void)run:(NSString *)scrimpt {
    [self run:scrimpt completion:^(BOOL success, id result, NSError *error) {
        NSLog(@"Success %d %@ %@", success, result, error);
    }];
}

- (void)run:(NSString *)scrimpt completion:(void (^)(BOOL success, id result, NSError *error))completion {

    if ([scrimpt length] == 0) {
        if (completion) {
            completion(YES, nil, nil);  //Empty is valid, but does nothing.
        }
        return;
    }

    MADSymbolTable *table = [MADSymbolTable new];
    [self setSymbolTable:table];
    ScrimptNodes = [NSMutableArray array];

    __block BOOL finished = NO;
    Scrimpted = ^(BOOL success, id result, NSError *error) {
        if (finished) {
            return;
        }
        finished = YES;
        if (completion) {
            completion(success, result, error);
        }
    };

    ScrimptData = ^id(NSString *key) {
        return [[self datasource] dataForkey:key];
    };

    ScrimptSymbol = ^id(NSString *key) {
        return [[self symbolTable] symbolForString:key];
    };

    ScrimptSymbolReference = ^(NSString *symbol, NSString *filename, NSInteger flags, NSInteger line, NSInteger column) {
        MADSymbolReference *symbolReference = [MADSymbolReference symbolReferenceWithSymbol:symbol filename:filename flags:flags line:line andColumns:column];
        return [[self symbolTable] addSymbolReference:symbol reference:symbolReference];
    };

    ScrimptSymbolTable = ^MADSymbolTable *(void) {
        return [self symbolTable];
    };

    YY_BUFFER_STATE buffer = [self scan:scrimpt];
    if (buffer == NULL) {
        NSError *error = [self errorWithMessage:@"The script could not be read as UTF-8."];
        Scrimpted(NO, nil, error);
        [self reset];
        return;
    }

    BOOL parsed = [self parse];
    if (!finished) {
        if (parsed) {
            Scrimpted(YES, nil, nil);
        } else {
            Scrimpted(NO, nil, [self errorWithMessage:@"Syntax error."]);
        }
    }
    [self cleanup:buffer];
    [self reset];
}

- (NSError *)errorWithMessage:(NSString *)message {
    return [NSError errorWithDomain:@"Scrimpter"
                               code:1
                           userInfo:@{ NSLocalizedDescriptionKey : message }];
}

- (YY_BUFFER_STATE)scan:(NSString *)scrimpt {
    /* A trailing newline lets the scanner's end-of-line rules (unterminated
       strings, comments) fire on the final line. */
    NSString *source = [scrimpt stringByAppendingString:@"\n"];
    const char *cscrimpt = [source cStringUsingEncoding:NSUTF8StringEncoding];
    if (cscrimpt == NULL) {
        return NULL;
    }
    return yy_scan_string(cscrimpt);
}

- (BOOL)parse {
    return yyparse() == 0;
}

- (void)cleanup:(YY_BUFFER_STATE)buffer {
    yy_delete_buffer(buffer);
}

- (void)reset {
    ScrimptData = nil;
    ScrimptSymbol = nil;
    ScrimptSymbolReference = nil;
    ScrimptSymbolTable = nil;
    Scrimpted = nil;
    ScrimptNodes = nil;
}

@end
