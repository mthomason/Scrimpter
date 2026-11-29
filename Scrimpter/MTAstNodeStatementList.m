//
//  MTAstNodeStatementList.m
//  Scrimpter
//
//  Created by Michael Thomason on 6/23/14.
//  Copyright © 2012-2026 Michael Thomason. SPDX-License-Identifier: MIT
//

#import "MTAstNodeStatementList.h"
#import "MADValue.h"

@implementation MTAstNodeStatementList

- (instancetype)initWithStatement:(MTAbstractSyntaxTree *)statement andList:(MTAbstractSyntaxTree *)list {
    MTPair *pair = [MTPair newPairWithLeft:statement andRight:list];
    self = [super initWithNodeType:SCNodeTypeStatementList andValues:pair];
    if (self) {
        
    }
    return self;
}

- (SCNodeType)nodetype {
    return SCNodeTypeStatementList;
}

- (MTAbstractSyntaxTree *)statement {
    return self.leftAST;
}

- (MTAbstractSyntaxTree *)statementList {
    return  self.rightAST;
}

- (MADValue *)evaluate {
    MADValue *result = [[self statement] evaluate];
    if (result != nil && result.type == SCVarableTypeReturn) {
        return result;
    }
    MADValue *rest = [[self statementList] evaluate];
    return rest != nil ? rest : result;
}

@end
