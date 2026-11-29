//
//  MTAstNodeResult.m
//  Scrimpter
//
//  Created by Michael Thomason on 6/23/14.
//  Copyright © 2012-2026 Michael Thomason. SPDX-License-Identifier: MIT
//

#import "MTAstNodeResult.h"
#import "MADValue.h"
#import "MTAbstractSyntaxTree.h"

@implementation MTAstNodeResult

- (instancetype)initWithResult:(MTAbstractSyntaxTree *)expression {
    self = [super initWithData:nil leftTree:expression rightTree:nil];
    if (self) {
        [self setNodetype:SCNodeTypeResult];
        [self registerWithActiveRun];
    }
    return self;
}

- (MTAbstractSyntaxTree *)expression {
    return self.leftAST;
}

- (MADValue *)evaluate {
    MADValue *value = [[self expression] evaluate];
    if (value == nil) {
        value = [MADValue nullValue];
    }
    /* Wrap the value so MTAstNodeStatementList stops evaluating. */
    return [MADValue value:value withType:SCVarableTypeReturn];
}

@end
