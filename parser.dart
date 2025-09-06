import 'tokenizer.dart';

void vari(List list){
  globals[list[0]] = list[1];
}

// EXPRESSIONS

abstract class Expression {
  String get type;
  Object eval();
  Object plus(Expression other) => throw "$runtimeType does not support plus";
}

//Functions - pre-set to run

class FunctionExpression extends Expression {
  FunctionExpression(this.func, this.value);
  Function func;
  String get type => "Function";
  Expression value;
  factory FunctionExpression.parse(TokenGetter tokens){
    Expression fun = parseValue(tokens) ?? tokens.getToken() ?? FunctionExpression(print, null);
    Object value = tokens.peekToken() is Identifier && globals[(tokens.peekToken() as Identifier).name] is Equals ? Equals() : parseExpression(tokens) ?? tokens.getToken();
    if (value is Equals) 
      tokens.getToken();
    //print("DBUG: `${fun.runtimeType} ${value.runtimeType}`");
    if(fun is IdentifierExpression && value is Equals) {
      //print("DBUG: $fun = ");
      return FunctionExpression(vari, ListExpression([fun.name, parseExpression(tokens).eval()]));
    } else if (fun.eval() is Function) {
      //print("DBUG: $fun : $value");
      return FunctionExpression(fun.eval(), value as Expression);
    }
    //print("DBUG: print fun");
    return FunctionExpression(print, fun);
  }
  Object eval() {
    Object val = value?.eval() ?? "$value";
    return func(val) ?? "void";
  }
  String toString() => "Func($value)";
}

//Lists

class ListExpression extends Expression{
  ListExpression(this.value);
  String get type => "List";
  List<Object> value;
  List plus(Expression other) {
    Object value = other.eval();
    if(value is List) {
      return eval() + value;
    }
    throw "RuntimeTypeError: $type and ${other.type} cannot be added";
  }
  List<Object> eval() => value;
  factory ListExpression.parse(TokenGetter tokens) {
    Object token = tokens.peekToken();
    List<Object> result = [];
    while(token is! CloseBracket) {
      result.add(parseValue(tokens).eval());
      token = tokens.peekToken();
    }
    tokens.getToken();
    return ListExpression(result);
  }
  String toString() => "$value";
}

//Strings

class StringExpression extends Expression{
  String value;
  String get type => "String";
  StringExpression(this.value);
  String eval() => "$value";
  String toString() => "\"$value\"";
  String plus(Expression other) {
    Object value = other.eval();
    if(value is String) {
      return eval() + value;
    }
    throw "RuntimeTypeError: $this($type) and $value(${other.type}) cannot be added";
  }
}

//Integers

class IntExpression extends Expression{
  int value;
  String get type => "Integer";
  IntExpression(this.value);
  int eval() => value;
  String toString() => "$value";
  int plus(Expression other) {
    Object value = other.eval();
    if(value is int) {
      return eval() + value;
    }
    throw "$type and ${other.type} cannot be combined";
  }
}

//Plus operasor

class PlusExpression extends Expression{
  PlusExpression(this.one, this.two);
  String get type => "Plus";
  final Expression one;
  final Expression two;
  Object eval() {
    return one.plus(two);
  }
  String toString() => "$one + $two";
}

//Reference to a variaake
class IdentifierExpression extends Expression{
  IdentifierExpression(this.name);
  String name;
  String get type => rawToExpr(eval()).type + "I";
  Object plus(Expression other) {
    return rawToExpr(eval()).plus(other);
  }
  Object eval() {
    //print("DBUG: $globaks");
    return globals[name] ?? "undefined";
  }
  String toString() => "IdentiferExpression($name)";
}

//Error expr
class UnknownExpression extends Expression {
  String get type => "???";
  String eval() {
    throw "Internal error";
  }
}

// OTHER

//Parse unknown value

Expression parseExpression(TokenGetter tokens) {
  Expression original = parseValue(tokens);
  Object nextToken = tokens.getToken();
  if(nextToken == "NULL") {
    return original;
  } else {
    if (nextToken == "plus") {
      Object nextExpression = parseExpression(tokens);
      return PlusExpression(original, nextExpression);
    } else {
      print("ParserSyntaxError: got unknown token $nextToken from parseExpression");
      return parseExpression(tokens);
    }
  }
}
typedef void Fun(Object object);
Expression rawToExpr(Object value) {
  switch(value.runtimeType) {
    case List:
      return ListExpression(value);
    case String:
      return StringExpression(value);
    case int:
      return IntExpression(value);
    case Fun:
      return FunctionExpression(value, StringExpression("Unknown"));
    case Identifier:
      return rawToExpr(globals[(value as Identifier).name]);
  }
  print("\"${value.runtimeType} is not a $Fun\" is unknown");
  return UnknownExpression();
}

Expression parseValue(TokenGetter tokens) {
  Object token = tokens.getToken();
  //print("DBUG: Token $token");
  if (token is OpenBracket) {
    return ListExpression.parse(tokens);
  } else if (token is String) {
    return StringExpression(token);
  } else if (token is int) {
    return IntExpression(token);
  } else if (token is Identifier) {
    return IdentifierExpression((token as Identifier).name);
  } else { 
    return null;
  }
}

class TokenGetter{
  TokenGetter(this._tokens);
  final List<Object> _tokens;
  int _index = 0;
  Object getToken() {
    if(_index >= _tokens.length) {
      return "NULL";
    }
    Object token = _tokens[_index];
    _index++;
    return token;
  }

  Object peekToken() {
    if(_index >= _tokens.length) {
      return null;
    }
    Object token = _tokens[_index];
    return token;
  }
}

//Create token getter and go to function parser

Expression parse(List<Object> tokens) {
  TokenGetter tokenGetter = TokenGetter(tokens);
  return FunctionExpression.parse(tokenGetter);
}

//Run FunctionExpression

Object run(String line) {
  return parse(tokenize(line)).eval();
}
