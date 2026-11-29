/* A Bison parser, made by GNU Bison 3.8.2.  */

/* Bison interface for Yacc-like parsers in C

   Copyright (C) 1984, 1989-1990, 2000-2015, 2018-2021 Free Software Foundation,
   Inc.

   This program is free software: you can redistribute it and/or modify
   it under the terms of the GNU General Public License as published by
   the Free Software Foundation, either version 3 of the License, or
   (at your option) any later version.

   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
   GNU General Public License for more details.

   You should have received a copy of the GNU General Public License
   along with this program.  If not, see <https://www.gnu.org/licenses/>.  */

/* As a special exception, you may create a larger work that contains
   part or all of the Bison parser skeleton and distribute that work
   under terms of your choice, so long as that work isn't itself a
   parser generator using the skeleton or a modified version thereof
   as a parser skeleton.  Alternatively, if you modify or redistribute
   the parser skeleton itself, you may (at your option) remove this
   special exception, which will cause the skeleton and the resulting
   Bison output files to be licensed under the GNU General Public
   License without this special exception.

   This special exception was added by the Free Software Foundation in
   version 2.2 of Bison.  */

/* DO NOT RELY ON FEATURES THAT ARE NOT DOCUMENTED in the manual,
   especially those whose name start with YY_ or yy_.  They are
   private implementation details that can be changed or removed.  */

#ifndef YY_YY_SCRIMPTER_GENERATED_PARSER_H_INCLUDED
# define YY_YY_SCRIMPTER_GENERATED_PARSER_H_INCLUDED
/* Debug traces.  */
#ifndef YYDEBUG
# define YYDEBUG 0
#endif
#if YYDEBUG
extern int yydebug;
#endif
/* "%code requires" blocks.  */
#line 60 "Scrimpter/parser.ym"

    extern char *filename;

    typedef struct YYLTYPE {
        NSInteger first_line;
        NSInteger first_column;
        NSInteger last_line;
        NSInteger last_column;
        char *filename;
    } YYLTYPE;
    # define YYLTYPE_IS_DECLARED 1

    # define YYLLOC_DEFAULT(Current, Rhs, N) \
    do	\
        if (N) { \
            (Current).first_line   = YYRHSLOC (Rhs, 1).first_line; \
            (Current).first_column = YYRHSLOC (Rhs, 1).first_column; \
            (Current).last_line    = YYRHSLOC (Rhs, N).last_line; \
            (Current).last_column  = YYRHSLOC (Rhs, N).last_column;	\
            (Current).filename     = YYRHSLOC (Rhs, 1).filename; \
        } else {    /* empty RHS */ \
            (Current).first_line   = (Current).last_line   = YYRHSLOC (Rhs, 0).last_line; \
            (Current).first_column = (Current).last_column = YYRHSLOC (Rhs, 0).last_column;	\
            (Current).filename  = NULL; \
        } \
    while (0)

    #define YY_LOCATION_PRINT(File, Loc) \
                fprintf (File, "%d.%d-%d.%d", (Loc).first_line, (Loc).first_column, (Loc).last_line, (Loc).last_column)

#line 80 "Scrimpter/Generated/parser.h"

/* Token kinds.  */
#ifndef YYTOKENTYPE
# define YYTOKENTYPE
  enum yytokentype
  {
    YYEMPTY = -2,
    YYEOF = 0,                     /* "end of file"  */
    YYerror = 256,                 /* error  */
    YYUNDEF = 257,                 /* "invalid token"  */
    COMPARESON = 258,              /* COMPARESON  */
    ERROR = 259,                   /* ERROR  */
    RETURN = 260,                  /* RETURN  */
    VARABLE = 261,                 /* VARABLE  */
    BOOLEAN = 262,                 /* BOOLEAN  */
    STRING = 263,                  /* STRING  */
    IF = 264,                      /* IF  */
    ELSE = 265,                    /* ELSE  */
    WHILE = 266,                   /* WHILE  */
    DO = 267,                      /* DO  */
    LET = 268,                     /* LET  */
    NUMBER = 269,                  /* NUMBER  */
    IDENTIFIER = 270,              /* IDENTIFIER  */
    UMINUS = 271                   /* UMINUS  */
  };
  typedef enum yytokentype yytoken_kind_t;
#endif

/* Value type.  */
#if ! defined YYSTYPE && ! defined YYSTYPE_IS_DECLARED
union YYSTYPE
{
#line 91 "Scrimpter/parser.ym"

    __unsafe_unretained MTAbstractSyntaxTree    *ast;
    NSInteger                                   fn;
    double                                      d;
    __unsafe_unretained NSNumber                *number;
    bool                                        b;
    __unsafe_unretained MADSymbol               *sym;
    __unsafe_unretained MADSymbolReference      *symref;
    __unsafe_unretained id                      value;
    __unsafe_unretained NSString                *identifier;
    __unsafe_unretained NSString                *strval;
    __unsafe_unretained NSString                *fuctname;

#line 127 "Scrimpter/Generated/parser.h"

};
typedef union YYSTYPE YYSTYPE;
# define YYSTYPE_IS_TRIVIAL 1
# define YYSTYPE_IS_DECLARED 1
#endif

/* Location type.  */
#if ! defined YYLTYPE && ! defined YYLTYPE_IS_DECLARED
typedef struct YYLTYPE YYLTYPE;
struct YYLTYPE
{
  int first_line;
  int first_column;
  int last_line;
  int last_column;
};
# define YYLTYPE_IS_DECLARED 1
# define YYLTYPE_IS_TRIVIAL 1
#endif


extern YYSTYPE yylval;
extern YYLTYPE yylloc;

int yyparse (void);


#endif /* !YY_YY_SCRIMPTER_GENERATED_PARSER_H_INCLUDED  */
