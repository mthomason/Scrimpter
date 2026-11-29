//
//  MTAbstractSyntaxTree.m
//  Scrimpter
//
//  Created by Michael Thomason on 6/21/14.
//  Copyright © 2012-2026 Michael Thomason. SPDX-License-Identifier: MIT
//

#import "MTAbstractSyntaxTree.h"
#import "MADValue.h"
#import "MADSymbol.h"

@implementation MTAbstractSyntaxTree

/* Bison's C union holds the parser's nodes without retaining them; the
   active run keeps them alive so they survive until evaluation. */
- (void)registerWithActiveRun {
    if (ScrimptNodes != nil) {
        [ScrimptNodes addObject:self];
    }
}

- (id)initWithNodeType:(SCNodeType)type andValues:(MTPair *)values {
    self = [super initWithData:nil leftTree:[values left] rightTree:[values right]];
    if (self) {
        _nodetype = type;
        [self registerWithActiveRun];
    }
    return self;
}

- (MTAbstractSyntaxTree *)leftAST {
    return (MTAbstractSyntaxTree *)self.leftNode;
}

- (MTAbstractSyntaxTree *)rightAST {
    return (MTAbstractSyntaxTree *)self.rightNode;
}

- (MADValue *)evaluate {
    return [MADValue nullValue];
}

+ (NSString *)SCNodeTypeDescription:(SCNodeType)type {
    switch (type) {
        case SCNodeTypeArithmetic:
            return @"SCNodeTypeArithmetic";
        case SCNodeTypeComparison:
            return @"SCNodeTypeComparison";
        case SCNodeTypeUnaryMinus:
            return @"SCNodeTypeUnaryMinus";
        case SCNodeTypeExpression:
            return @"SCNodeTypeExpression";
        case SCNodeTypeExpressionList:
            return @"SCNodeTypeExpressionList";
        case SCNodeTypeStatement:
            return @"SCNodeTypeStatement";
        case SCNodeTypeStatementList:
            return @"SCNodeTypeStatementList";
        case SCNodeTypeSymbolList:
            return @"SCNodeTypeSymbolList";
        case SCNodeTypeIf:
            return @"SCNodeTypeIf";
        case SCNodeTypeWhile:
            return @"SCNodeTypeWhile";
        case SCNodeTypeResult:
            return @"SCNodeTypeResult";
        case SCNodeTypeNumberValue:
            return @"SCNodeTypeNumberValue";
        case SCNodeTypeStringValue:
            return @"SCNodeTypeStringValue";
        case SCNodeTypeBooleanValue:
            return @"SCNodeTypeBooleanValue";
        case SCNodeTypeSymbolReference:
            return @"SCNodeTypeSymbolReference";
        case SCNodeTypeAssignemnt:
            return @"SCNodeTypeAssignemnt";
        case SCNodeTypeBuiltInFunction:
            return @"SCNodeTypeBuiltInFunction";
        case SCNodeTypeUserFunction:
            return @"SCNodeTypeUserFunction";
        default:
            return @"Unknown";
    }
}

- (id)debugQuickLookObject {
    NSMutableString *description = [[NSMutableString alloc] init];
    NSString *type = [MTAbstractSyntaxTree SCNodeTypeDescription:self.nodetype];
    [description appendFormat:@"********* %@ *********\n", type];
    [description appendString:@"*********"];
    return description;
}

@end
