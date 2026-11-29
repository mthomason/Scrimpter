//
//  MTAstNodeFlow.m
//  Scrimpter
//
//  Created by Michael Thomason on 6/21/14.
//  Copyright © 2012-2026 Michael Thomason. SPDX-License-Identifier: MIT
//

#import "MTAstNodeFlow.h"
#import "MADValue.h"

@interface MTAstNodeFlow ()

@property (nonatomic, assign) SCFlowType flowType;
@property (nonatomic, strong, readwrite) MTAbstractSyntaxTree *condition;

@end

@implementation MTAstNodeFlow

- (instancetype)initConditionalWithIfList:(MTAbstractSyntaxTree *)iflist thenList:(MTAbstractSyntaxTree *)thenlist andCondition:(MTAbstractSyntaxTree *)condition {
    self = [super init];
    if (self) {
        [self setFlowType:SCFlowTypeIf];
        [self setLeftNode:iflist];
        [self setRightNode:thenlist];
        [self setCondition:condition];
        [self registerWithActiveRun];
    }
    return self;
}

- (instancetype)initLoopWithList:(MTAbstractSyntaxTree *)list andCondition:(MTAbstractSyntaxTree *)condition {
    self = [super init];
    if (self) {
        [self setFlowType:SCFlowTypeWhile];
        [self setLeftNode:list];
        [self setCondition:condition];
        [self registerWithActiveRun];
    }
    return self;
}

- (SCNodeType)nodetype {
    SCNodeType type;
    switch (self.flowType) {
        case SCFlowTypeIf:
            type = SCNodeTypeIf;
            break;
        case SCFlowTypeWhile:
            type = SCNodeTypeWhile;
            break;
        default:
            type = SCNodeTypeIf;
            NSAssert(false, @"Not set at %s", __PRETTY_FUNCTION__);
            break;
    }
    return type;
}

- (BOOL)conditionIsTrue {
    MADValue *conditionValue = [self.condition evaluate];
    return conditionValue != nil && [[conditionValue value] boolValue];
}

- (MADValue *)evaluate {
    MADValue *result = [MADValue nullValue];
    switch (self.flowType) {
        case SCFlowTypeIf: {
            if ([self conditionIsTrue]) {
                MADValue *value = [self.leftAST evaluate];
                if (value != nil) {
                    result = value;
                }
            } else if (self.rightAST != nil) {
                MADValue *value = [self.rightAST evaluate];
                if (value != nil) {
                    result = value;
                }
            }
            break;
        }
        case SCFlowTypeWhile: {
            while ([self conditionIsTrue]) {
                MADValue *value = [[self leftAST] evaluate];
                if (value == nil) {
                    value = [MADValue nullValue];
                }
                result = value;
                /* A return inside the body leaves the loop. */
                if (result.type == SCVarableTypeReturn) {
                    break;
                }
            }
            break;
        }
        default:
            NSAssert(false, @"Not set at %s", __PRETTY_FUNCTION__);
            break;
    }
    return result;
}

- (MTAbstractSyntaxTree *)thenList {
    return self.leftAST;
}

- (MTAbstractSyntaxTree *)elseList {
    return self.rightAST;
}

@end
