Map<String, Object> globals = {"print": myPrint, "false": false, "true": true, "is": Equals(), "plus": Plus()};

enum State { Start, Int, Identifer, String, StringEscaped, CharCodeInt}

Object myPrint(Object obj) {
  print(obj);
  return obj;
}

class OpenBracket{}
class CloseBracket{}
class Equals{String toString() => "=";}
class Plus{}
class Identifier{
  Identifier(this.name);
  final String name;
  String toString() => "Identifer($name)";
  operator ==(Object other) {
    return globals[name] == globals[other];
  }
}

Iterable<int> runesOf(String input) sync* {
  yield* input.runes;
  yield -1;
}

List<Object> tokenize(String string) {
  State state = State.Start;
  String curString = '';
  List<Object> curList = [];
  bool asList = false;
  List<Object> result = [];
  List<int> runes = runesOf(string).toList();
  int index = 0;
  while (index < runes.length) {
    int char = runes[index];
    switch (state) {
      // DEFAULT

      case State.Start: {
        if (char == 32) { // space
          // skip whitespace
        } else if (char >= 97 && char <= 122) { // a-z
          curString = String.fromCharCode(char);
          state = State.Identifer;
        } else if (char >= 48 && char <= 57 || // 0-9
                   char == 45) {// -
          curString = String.fromCharCode(char);
          state = State.Int;
        } else if (char == 34) {// "
          curString = '';
          state = State.String;
        } else if (char == 91) {// [
          result.add(OpenBracket());
        } else if (char == 92) {
          state = State.CharCodeInt;
        } else if (char == 93) {// ]
          result.add(CloseBracket());
        } else if (char == -1){
          
        } else {
          throw "LexerError: Ascii code $char not recognized.";
        }
        break;
      }

      //INTEGER like -3, 234, -234

      case State.Int: {
        if (char >= 48 && char <= 57) {// 0-9
          curString += String.fromCharCode(char);
        } else {
          result.add(int.parse(curString));
          state = State.Start;
          continue;
        }
        break;
      }

      //IDENTIFIER like print, foofoo, coolbool

      case State.Identifer: {
        if (char >= 97 && char <= 122) {
          curString += String.fromCharCode(char);
        } else {
          result.add(Identifier(curString));
          state = State.Start;
          continue;
        }
        break;
      }

      //STRING like "add", "bob", "&*&"

      case State.String: {
        if (char == 92) {// \
          state = State.StringEscaped;
        } else if (char == 34) {// "
          result.add(curString);
          state = State.Start;
        } else if (char == -1) {
          throw "LexerError: Unterminated string.";
        } else {
          curString += String.fromCharCode(char);
        }
        break;
      }

      //ESCAPED CHAR IN STRING like \n, \\, \" (inside string) 

      case State.StringEscaped: {
        if (char == 34) {// "
          curString += String.fromCharCode(char);
        } else if (char == 110) {// n
          curString += "\n";
        } else if (char == 92) {// \
          curString += "\\";
        } else if (char == -1) {
          state = State.String;
          continue;
        } else {
          throw "LexerError: Ascii code $char does not need escaping";
        }
        state = State.String;
        break;
      }

      //INT FROM CHAR CODE like \a, \ , \\, \], \3

      case State.CharCodeInt: {
        result.add(char);
        state = State.Start;
        break;
      }
    }
    index += 1;
  } 
  return result;
}