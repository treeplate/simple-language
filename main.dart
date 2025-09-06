import 'dart:io';
import 'parser.dart';
import 'tokenizer.dart';

File myFile = new File('file.play');

bool deepEqual(List a, List b) {
  int c = -1;
  return a.every((Object d) {c++; return d == b[c];} );
}

bool equal(Object a, Object b) {
  if(a is List && b is List) {
    return deepEqual(a as List, b as List);
  }
  return a == b;
}

void main() async {
  List<String> fileAsList = await myFile.readAsLines();
  //print(tokenize("\"\\\\\""));
  stdout.writeln("TESTS\n-----------------------");
  print("==Addition tests==");
  asert(run("print 1 plus 1") == 2, "1+1!=2");
  asert(run("print 1 plus 1 plus 1") == 3, "1+1+1!=3");
  asert(run("print 61 plus -51") == 10, "(61)+(-51)!=10");
  print("==String concatenation==");
  asert(run("print \"there\" plus \" are\" plus \" three strings\"") == "there are three strings", "String addition failed");
  print("==List addition==");
  asert(equal(run("print [\"EAL\"] plus [] plus [\"SEAL\"]"), ["EAL", "SEAL"]), "['EAL']+['SEAL']!= ['EAL', 'SEAL']");
  print("----------------------\nTESTS SUCCEDED");
  for(String line in fileAsList) {
    try {
      run(line);
    } on String catch (message) {
      print("$message");
    }
   }
}

void asert(bool boolean, String message) {
  if(!boolean) {
    throw message;
  }
}
