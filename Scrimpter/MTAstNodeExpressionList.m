//
//  MTAstNodeExpressionList.m
//  Scrimpter
//
//  Created by Michael Thomason on 6/30/14.
//  Copyright © 2012-2026 Michael Thomason. SPDX-License-Identifier: MIT
//

#import "MTAstNodeExpressionList.h"
#import "MADValue.h"

@implementation MTAstNodeExpressionList

- (instancetype)initWithExpression:(MTAbstractSyntaxTree *)expression andList:(MTAbstractSyntaxTree *)list {
    MTPair *pair = [MTPair newPairWithLeft:expression andRight:list];
    self = [super initWithNodeType:SCNodeTypeExpressionList andValues:pair];
    if (self) {
        
    }
    return self;
}

- (SCNodeType)nodetype {
    return SCNodeTypeExpressionList;
}

- (MTAbstractSyntaxTree *)expression {
    return self.leftAST;
}

- (MTAbstractSyntaxTree *)expressionList {
    return self.rightAST;
}

- (MADValue *)evaluate {
    MADValue *value = [[self expression] evaluate];
    MADValue *rest = [[self expressionList] evaluate];
    return rest != nil ? rest : value;
}

@end
