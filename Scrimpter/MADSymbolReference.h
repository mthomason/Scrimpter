//
//  MADSymbolReference.h
//  Scrimpter
//
//  Created by Michael Thomason on 6/18/14.
//  Copyright © 2012-2026 Michael Thomason. SPDX-License-Identifier: MIT
//

#ifndef MAD_Scrimpter_MADSymbolReference_h
#define MAD_Scrimpter_MADSymbolReference_h

#import <Foundation/Foundation.h>

@interface MADSymbolReference : NSObject

@property (nonatomic, copy, readonly) NSString *symbol;
@property (nonatomic, copy, readonly) NSString *filename;
@property (nonatomic, readonly) NSInteger line;
@property (nonatomic, readonly) NSInteger column;

+ (id)symbolReferenceWithSymbol:(NSString *)symbol filename:(NSString *)filename flags:(NSInteger)flags line:(NSInteger)line andColumns:(NSInteger)columns;

@end

#endif
