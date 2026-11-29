//
//  MADSymbol.h
//  Scrimpter
//
//  Created by Michael Thomason on 6/18/14.
//  Copyright © 2012-2026 Michael Thomason. SPDX-License-Identifier: MIT
//

#ifndef MAD_Scrimpter_MADSymbol_h
#define MAD_Scrimpter_MADSymbol_h

#import <Foundation/Foundation.h>

@class MADSymbol, MADSymbolReference, MADValue, MADSymbolTable;

/* Per-run hooks installed by MADScrimpter.  The scanner, parser and AST
   nodes use them; they are single-run globals. */
extern MADSymbolReference *(^ScrimptSymbolReference)(NSString *symbol, NSString *filename, NSInteger flags, NSInteger line, NSInteger columns);
extern id (^ScrimptData)(NSString *key);    //For gettting values from dictionary
extern MADSymbol *(^ScrimptSymbol)(NSString *key);
extern MADSymbolTable *(^ScrimptSymbolTable)(void);
extern void (^Scrimpted)(BOOL success, id result, NSError *error);

/* Bison's C union holds AST nodes as __unsafe_unretained pointers, so the
   run keeps every node it creates alive here until evaluation finishes. */
extern NSMutableArray *ScrimptNodes;

@interface MADSymbol : NSObject

@property (nonatomic, strong) MADValue *mvalue;
@property (nonatomic, copy, readonly) NSString *name;

- (id)initWithName:(NSString *)name;
- (void)addReference:(MADSymbolReference *)symbolReference;

@end

#endif
