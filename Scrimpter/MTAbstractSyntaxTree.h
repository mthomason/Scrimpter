//
//  MTAbstractSyntaxTree.h
//  Scrimpter
//
//  Created by Michael Thomason on 6/21/14.
//  Copyright © 2012-2026 Michael Thomason. SPDX-License-Identifier: MIT
//

#ifndef MAD_MADScrimpter_MTAbstractSyntaxTree_h
#define MAD_MADScrimpter_MTAbstractSyntaxTree_h

#import <MADDataStructures/MADDataStructures.h>

typedef NS_ENUM(NSUInteger, SCNodeType) {
    SCNodeTypeArithmetic,
    SCNodeTypeComparison,
    SCNodeTypeUnaryMinus,
    SCNodeTypeExpression,
    SCNodeTypeExpressionList,
    SCNodeTypeStatement,
    SCNodeTypeStatementList,
    SCNodeTypeSymbolList,
    SCNodeTypeIf,
    SCNodeTypeWhile,
    SCNodeTypeResult,
    SCNodeTypeNumberValue,
    SCNodeTypeStringValue,
    SCNodeTypeBooleanValue,
    SCNodeTypeSymbolReference,
    SCNodeTypeAssignemnt,
    SCNodeTypeBuiltInFunction,
    SCNodeTypeUserFunction,
};

typedef NS_ENUM(NSUInteger, SCCompareson) {
    SCComparesonGreaterThan,
    SCComparesonLessThan,
    SCComparesonEqualTo,
    SCComparesonNotEqualTo,
    SCComparesonGreatThanOrEqualTo,
    SCComparesonLessThanOrEqualTo,
};

typedef NS_ENUM(NSInteger, SCArithmetic) {
    SCArithmeticAdd,
    SCArithmeticSubtract,
    SCArithmeticMultiply,
    SCArithmeticDivide,
};

@class MTPair, MADValue, MADSymbolReference, MADSymbol;

@interface MTAbstractSyntaxTree : MTTree

@property (nonatomic, assign) SCNodeType nodetype;
@property (readonly) MTAbstractSyntaxTree *leftAST;
@property (readonly) MTAbstractSyntaxTree *rightAST;

- (id)initWithNodeType:(SCNodeType)type andValues:(MTPair *)values;
- (MADValue *)evaluate;

/* Keeps the node alive for the duration of the active run.  Bison's union
   stores AST pointers without retaining them, so each node registers itself
   with the run's node arena as it is created. */
- (void)registerWithActiveRun;

@end

#endif
