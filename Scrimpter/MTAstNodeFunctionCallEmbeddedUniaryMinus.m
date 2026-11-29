//
//  MTAstNodeEmbeddedFunctionCall.m
//  Scrimpter
//
//  Created by Michael Thomason on 6/21/14.
//  Copyright © 2012-2026 Michael Thomason. SPDX-License-Identifier: MIT
//

#import "MTAstNodeFunctionCallEmbeddedUniaryMinus.h"
#import "MADValue.h"

@interface MTAstNodeFunctionCallEmbeddedUniaryMinus ()

@end

@implementation MTAstNodeFunctionCallEmbeddedUniaryMinus

- (instancetype)initWithValueForUniaryMinus:(MTAbstractSyntaxTree *)value {
    MTPair *pair = [MTPair newPairWithLeft:value andRight:nil];
    self = [super initWithNodeType:SCNodeTypeUnaryMinus andValues:pair];
    if (self) {

    }
    return self;
}

- (SCNodeType)nodetype {
    return SCNodeTypeUnaryMinus;
}

- (MADValue *)evaluate {
    MADValue *value = [self.leftAST evaluate];
    if (value == nil) {
        return [MADValue nullValue];
    }
    return [MTAstNodeFunctionCallEmbeddedUniaryMinus uniaryMinus:value];
}

+ (MADValue *)uniaryMinus:(MADValue *)value {
    NSNumber *um = [NSNumber numberWithDouble:-[value doubleValue]];
    return [MADValue value:um withType:SCVarableTypeDouble];
}

@end
