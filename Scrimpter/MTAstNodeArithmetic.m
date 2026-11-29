//
//  MTAstNodeArithmetic.m
//  Scrimpter
//
//  Created by Michael Thomason on 6/22/14.
//  Copyright © 2012-2026 Michael Thomason. SPDX-License-Identifier: MIT
//

#import "MTAstNodeArithmetic.h"
#import "MADValue.h"

@interface MTAstNodeArithmetic ()

@property (nonatomic, assign) SCArithmetic procedure;

@end

@implementation MTAstNodeArithmetic

- (instancetype)initWithArithmeticProcedure:(SCArithmetic)procedure withValues:(MTPair *)values {
    self = [super initWithNodeType:SCNodeTypeArithmetic andValues:values];
    if (self) {
        [self setProcedure:procedure];
    }
    return self;
}

- (MADValue *)evaluate {
    MADValue *left = [self.leftAST evaluate];
    MADValue *right = [self.rightAST evaluate];
    if (left == nil || right == nil ||
        left.type == SCVarableTypeNull || right.type == SCVarableTypeNull) {
        return [MADValue nullValue];
    }
    double leftValue = [left doubleValue];
    double rightValue = [right doubleValue];
    if (self.procedure == SCArithmeticDivide && rightValue == 0) {
        return [MADValue nullValue];
    }
    double result;
    switch (self.procedure) {
        case SCArithmeticAdd:
            result = leftValue + rightValue;
            break;
        case SCArithmeticSubtract:
            result = leftValue - rightValue;
            break;
        case SCArithmeticMultiply:
            result = leftValue * rightValue;
            break;
        case SCArithmeticDivide:
            result = leftValue / rightValue;
            break;
        default:
            result = leftValue + rightValue;
            break;
    }
    NSNumber *nv = [NSNumber numberWithDouble:result];
    return [MADValue value:nv withType:SCVarableTypeDouble];
}

- (SCNodeType)nodetype {
    return SCNodeTypeArithmetic;
}

- (id)debugQuickLookObject {
    NSMutableString *description = [[NSMutableString alloc] init];
    [description appendFormat:@"********* MTAstNodeArithmetic *********\n"];
    switch (self.procedure) {
        case SCArithmeticAdd:
            [description appendString:@"Add"];
            break;
        case SCArithmeticSubtract:
            [description appendString:@"Subtract"];
            break;
        case SCArithmeticMultiply:
            [description appendString:@"Multiply"];
            break;
        case SCArithmeticDivide:
            [description appendString:@"Divide"];
            break;
        default:
            [description appendString:@"Unknown"];
            break;
    }
    [description appendFormat:@"*********"];
    return description;
}

@end
