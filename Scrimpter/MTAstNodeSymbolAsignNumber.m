//
//  MTAstNodeSymbolAsignNumber.m
//  Scrimpter
//
//  Created by Michael Thomason on 6/21/14.
//  Copyright © 2012-2026 Michael Thomason. SPDX-License-Identifier: MIT
//

#import "MTAstNodeSymbolAsignNumber.h"
#import "MTAbstractSyntaxTree.h"
#import "MADSymbol.h"
#import "MADValue.h"

@interface MTAstNodeSymbolAsignNumber ()

@property (nonatomic, strong, readwrite) MADSymbol *symbol;

@end

@implementation MTAstNodeSymbolAsignNumber

- (instancetype)initWithSymbol:(MADSymbol *)symbol andValue:(MTAbstractSyntaxTree *)value {
    MTPair *values = [[MTPair alloc] initWithLeft:nil andRight:value];
    self = [super initWithNodeType:SCNodeTypeAssignemnt andValues:values];
    if (self) {
        self.symbol = symbol;
    }
    return self;
}

- (MTTree *)leftNode {
    return nil;
}

- (MADValue *)evaluate {
    MADValue *result = [[self value] evaluate] ?: [MADValue nullValue];
    if (self.symbol == nil) {
        return result;
    }
    [self.symbol setMvalue:result];
    return result;
}

- (MTAbstractSyntaxTree *)value {
    return [self rightAST];
}

@end
