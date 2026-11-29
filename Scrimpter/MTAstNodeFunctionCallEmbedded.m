//
//  MTAstNodeEmbeddedFunctionCall.m
//  Scrimpter
//
//  Created by Michael Thomason on 6/21/14.
//  Copyright © 2012-2026 Michael Thomason. SPDX-License-Identifier: MIT
//

#import "MTAstNodeFunctionCallEmbedded.h"
#import "MTAstNodeExpressionList.h"
#import "MADValue.h"

@interface MTAstNodeFunctionCallEmbedded ()

@property (nonatomic, copy) NSString *functionName;
@property (nonatomic, assign) SCFunctionClass functionClass;
@property (nonatomic, assign) NSUInteger function;
@property (nonatomic, assign, getter=isValid) BOOL valid;

@end

@implementation MTAstNodeFunctionCallEmbedded

- (instancetype)initWithExpression:(MTAbstractSyntaxTree *)expression functionName:(NSString *)functionName andExpressionList:(MTAbstractSyntaxTree *)expressionList {
    MTPair *pair = [MTPair newPairWithLeft:expression andRight:expressionList];
    self = [super initWithNodeType:SCNodeTypeBuiltInFunction andValues:pair];
    if (self) {
        [self setFunctionName:functionName];
        [self setValid:YES];

        if ([functionName isEqualToString:@"concat"] || [functionName isEqualToString:@"concatenate"]) {
            [self setFunctionClass:SCFunctionClassString];
            [self setFunction:SCFunctionTypeStringConcat];
        } else if ([functionName isEqualToString:@"upper"]) {
            [self setFunctionClass:SCFunctionClassString];
            [self setFunction:SCFunctionTypeStringUpper];
        } else if ([functionName isEqualToString:@"lower"]) {
            [self setFunctionClass:SCFunctionClassString];
            [self setFunction:SCFunctionTypeStringLower];
        } else if ([functionName isEqualToString:@"power"]) {
            [self setFunctionClass:SCFunctionClassNumber];
            [self setFunction:SCFunctionTypeNumericPower];
        } else if ([functionName isEqualToString:@"floor"]) {
            [self setFunctionClass:SCFunctionClassNumber];
            [self setFunction:SCFunctionTypeNumericFloor];
        } else if ([functionName isEqualToString:@"ceiling"]) {
            [self setFunctionClass:SCFunctionClassNumber];
            [self setFunction:SCFunctionTypeNumericCeiling];
        } else if ([functionName isEqualToString:@"truncate"]) {
            [self setFunctionClass:SCFunctionClassNumber];
            [self setFunction:SCFunctionTypeNumericTruncate];
        } else if ([functionName isEqualToString:@"mod"]) {
            [self setFunctionClass:SCFunctionClassNumber];
            [self setFunction:SCFunctionTypeNumericModulus];
        } else if ([functionName isEqualToString:@"round"]) {
            [self setFunctionClass:SCFunctionClassNumber];
            [self setFunction:SCFunctionTypeNumericRound];
        } else {
            [self setValid:NO];
        }
    }
    return self;
}

- (SCNodeType)nodetype {
    return SCNodeTypeBuiltInFunction;
}

/* Walk the parser's right-nested argument list and evaluate each element. */
- (NSArray<MADValue *> *)argumentValues {
    NSMutableArray<MADValue *> *values = [NSMutableArray array];
    MTAbstractSyntaxTree *node = self.rightAST;
    while (node != nil) {
        MADValue *value;
        if ([node isKindOfClass:[MTAstNodeExpressionList class]]) {
            MTAstNodeExpressionList *list = (MTAstNodeExpressionList *)node;
            value = [list.expression evaluate];
            node = list.expressionList;
        } else {
            value = [node evaluate];
            node = nil;
        }
        [values addObject:value ?: [MADValue nullValue]];
    }
    return values;
}

- (MADValue *)evaluate {
    if (!self.valid) {
        return [MADValue nullValue];
    }
    switch (self.functionClass) {
        case SCFunctionClassBoolean:
            return [self evaluateBoolean];
        case SCFunctionClassString:
            return [self evaluateString];
        case SCFunctionClassNumber:
            return [self evaluateNumber];
        default:
            return [MADValue nullValue];
    }
}

- (MADValue *)evaluateNumber {
    MADValue *baseWrapper = [self.leftAST evaluate];
    if (baseWrapper == nil) {
        return [MADValue nullValue];
    }
    double base = [baseWrapper doubleValue];
    if (isnan(base)) {
        return [MADValue nullValue];
    }

    NSArray<MADValue *> *arguments = [self argumentValues];
    double r = NAN;
    switch ((SCFunctionTypeNumber)self.function) {
        case SCFunctionTypeNumericPower: {
            double exponent = arguments.count > 0 ? [arguments[0] doubleValue] : NAN;
            r = isnan(exponent) ? NAN : pow(base, exponent);
            break;
        }
        case SCFunctionTypeNumericCeiling:
            r = ceil(base);
            break;
        case SCFunctionTypeNumericFloor:
            r = floor(base);
            break;
        case SCFunctionTypeNumericTruncate:
            r = trunc(base);
            break;
        case SCFunctionTypeNumericRound:
            r = round(base);
            break;
        case SCFunctionTypeNumericModulus: {
            double divisor = arguments.count > 0 ? [arguments[0] doubleValue] : NAN;
            r = (isnan(divisor) || divisor == 0) ? NAN : fmod(base, divisor);
            break;
        }
        default:
            r = NAN;
            break;
    }

    if (isnan(r)) {
        return [MADValue nullValue];
    }
    return [MADValue value:[NSNumber numberWithDouble:r] withType:SCVarableTypeDouble];
}

- (MADValue *)evaluateString {
    MADValue *receiver = [self.leftAST evaluate];
    NSString *base = receiver != nil ? [receiver stringValue] : @"";
    NSString *result;
    switch ((SCFunctionTypeString)self.function) {
        case SCFunctionTypeStringConcat: {
            NSMutableString *concatenated = [NSMutableString stringWithString:base];
            for (MADValue *argument in [self argumentValues]) {
                [concatenated appendString:[argument stringValue]];
            }
            result = concatenated;
            break;
        }
        case SCFunctionTypeStringLower:
            result = [base lowercaseString];
            break;
        case SCFunctionTypeStringUpper:
            result = [base uppercaseString];
            break;
        default:
            result = base;
            break;
    }
    return [MADValue value:result withType:SCVarableTypeString];
}

- (MADValue *)evaluateBoolean {
    return [MADValue nullValue];
}

+ (MADValue *)uniaryMinus:(MADValue *)value {
    NSNumber *um = [NSNumber numberWithDouble:-[value doubleValue]];
    return [MADValue value:um withType:SCVarableTypeDouble];
}

@end
