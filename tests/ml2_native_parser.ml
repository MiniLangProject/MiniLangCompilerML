// Native semantic AST parity, dialect reset, strict grammar and diagnostics.
import mlc.modern_parser as modern
import mlc.minilang_parser as classic
import mlc.tools as tools

function canon(node)
  kind = tools.ast_kind(node)
  if kind == "Num" or kind == "Str" or kind == "Bool" then return kind + "(" + canon(tools.ast_value(node)) + ")" end if
  if kind == "VoidLit" then return "VoidLit" end if
  if kind == "Var" then return "Var(" + tools.ast_name(node) + ")" end if
  if kind == "Bin" then return "Bin(" + canon(tools.ast_left(node)) + "," + tools.ast_op(node) + "," + canon(tools.ast_right(node)) + ")" end if
  if kind == "Unary" then return "Unary(" + tools.ast_op(node) + "," + canon(tools.ast_right(node)) + ")" end if
  if typeof(node) == "array" then
    result = "["
    for each value in node
      result = result + canon(value) + ";"
    end for
    return result + "]"
  end if
  if typeof(node) == "void" then return "nil" end if
  if typeof(node) == "string" then return "s" + len(node) + ":" + node end if
  if typeof(node) == "int" or typeof(node) == "float" or typeof(node) == "bool" then return typeof(node) + ":" + node end if
  if kind == "ArrayLit" then
    return "ArrayLit(" + canon(node.items) + ";" + canon(node.stack_variadic) + ";" + ")"
  end if
  if kind == "IsType" then
    return "IsType(" + canon(node.expr) + ";" + canon(node.type_name) + ";" + canon(node.negated) + ";" + ")"
  end if
  if kind == "TypeGuard" then
    return "TypeGuard(" + canon(node.expr) + ";" + canon(node.type_name) + ";" + canon(node.optional) + ";" + canon(node.binding_write) + ";" + ")"
  end if
  if kind == "AsmExpr" then
    return "AsmExpr(" + canon(node.args) + ";" + canon(node.names) + ";" + canon(node.types) + ";" + canon(node.optional) + ";" + canon(node.modes) + ";" + canon(node.result_type) + ";" + canon(node.result_optional) + ";" + canon(node.instructions) + ";" + canon(node.unsafe) + ";" + ")"
  end if
  if kind == "Coalesce" then
    return "Coalesce(" + canon(node.left) + ";" + canon(node.right) + ";" + ")"
  end if
  if kind == "Call" then
    return "Call(" + canon(node.callee) + ";" + canon(node.args) + ";" + canon(node.arg_names) + ";" + ")"
  end if
  if kind == "Index" then
    return "Index(" + canon(node.target) + ";" + canon(node.index) + ";" + ")"
  end if
  if kind == "Member" then
    return "Member(" + canon(node.target) + ";" + canon(node.name) + ";" + ")"
  end if
  if kind == "SafeMember" then
    return "SafeMember(" + canon(node.target) + ";" + canon(node.name) + ";" + ")"
  end if
  if kind == "Lambda" then
    return "Lambda(" + canon(node.params) + ";" + canon(node.body) + ";" + canon(node.param_types) + ";" + canon(node.param_optional) + ";" + canon(node.param_defaults) + ";" + canon(node.variadic_index) + ";" + canon(node.return_type) + ";" + canon(node.return_optional) + ";" + ")"
  end if
  if kind == "DeferredCapture" then
    return "DeferredCapture(" + canon(node.offset) + ";" + ")"
  end if
  if kind == "Import" then
    return "Import(" + canon(node.path) + ";" + canon(node.alias) + ";" + canon(node.module) + ";" + ")"
  end if
  if kind == "NamespaceDecl" then
    return "NamespaceDecl(" + canon(node.name) + ";" + ")"
  end if
  if kind == "NamespaceDef" then
    return "NamespaceDef(" + canon(node.name) + ";" + canon(node.body) + ";" + ")"
  end if
  if kind == "Print" then
    return "Print(" + canon(node.expr) + ";" + ")"
  end if
  if kind == "Assign" then
    return "Assign(" + canon(node.name) + ";" + canon(node.expr) + ";" + canon(node.declared_type) + ";" + canon(node.declared_optional) + ";" + ")"
  end if
  if kind == "SynchronizedDecl" then
    return "SynchronizedDecl(" + canon(node.name) + ";" + canon(node.expr) + ";" + ")"
  end if
  if kind == "SynchronizedBlock" then
    return "SynchronizedBlock(" + canon(node.lock) + ";" + canon(node.body) + ";" + canon(node.cleanup) + ";" + ")"
  end if
  if kind == "SetMember" then
    return "SetMember(" + canon(node.obj) + ";" + canon(node.field) + ";" + canon(node.expr) + ";" + ")"
  end if
  if kind == "SetIndex" then
    return "SetIndex(" + canon(node.target) + ";" + canon(node.index) + ";" + canon(node.expr) + ";" + ")"
  end if
  if kind == "ConstDecl" then
    return "ConstDecl(" + canon(node.name) + ";" + canon(node.expr) + ";" + ")"
  end if
  if kind == "ExprStmt" then
    return "ExprStmt(" + canon(node.expr) + ";" + ")"
  end if
  if kind == "FunctionDef" then
    return "FunctionDef(" + canon(node.name) + ";" + canon(node.params) + ";" + canon(node.body) + ";" + canon(node.is_static) + ";" + canon(node.is_inline) + ";" + canon(node.is_synchronized) + ";" + canon(node.param_types) + ";" + canon(node.param_optional) + ";" + canon(node.param_defaults) + ";" + canon(node.variadic_index) + ";" + canon(node.return_type) + ";" + canon(node.return_optional) + ";" + canon(node.is_async) + ";" + canon(node.is_iterator) + ";" + canon(node._ml_locals) + ";" + canon(node._ml_globals_declared) + ";" + canon(node._ml_captures) + ";" + canon(node._ml_capture_depth) + ";" + canon(node._ml_nested_functions) + ";" + canon(node._ml_parent_fn) + ";" + canon(node._ml_boxed) + ";" + canon(node._ml_env_slots) + ";" + canon(node._ml_env_index) + ";" + canon(node._ml_capture_index) + ";" + canon(node._ml_env_hop) + ";" + canon(node._ml_stack_variadic_safe) + ";" + ")"
  end if
  if kind == "Return" then
    return "Return(" + canon(node.expr) + ";" + ")"
  end if
  if kind == "Yield" then
    return "Yield(" + canon(node.expr) + ";" + ")"
  end if
  if kind == "Defer" then
    return "Defer(" + canon(node.expr) + ";" + canon(node.site_id) + ";" + canon(node.offsets) + ";" + canon(node.capture_kind) + ";" + ")"
  end if
  if kind == "If" then
    return "If(" + canon(node.cond) + ";" + canon(node.then_body) + ";" + canon(node.elifs) + ";" + canon(node.else_body) + ";" + ")"
  end if
  if kind == "While" then
    return "While(" + canon(node.cond) + ";" + canon(node.body) + ";" + ")"
  end if
  if kind == "For" then
    return "For(" + canon(node.var) + ";" + canon(node.start) + ";" + canon(node.end_expr) + ";" + canon(node.body) + ";" + ")"
  end if
  if kind == "ForEach" then
    return "ForEach(" + canon(node.var) + ";" + canon(node.iterable) + ";" + canon(node.body) + ";" + ")"
  end if
  if kind == "Break" then
    return "Break(" + canon(node.count) + ";" + ")"
  end if
  if kind == "Continue" then
    return "Continue(" + ")"
  end if
  if kind == "GlobalDecl" then
    return "GlobalDecl(" + canon(node.names) + ";" + ")"
  end if
  if kind == "DoWhile" then
    return "DoWhile(" + canon(node.body) + ";" + canon(node.cond) + ";" + ")"
  end if
  if kind == "SwitchCase" then
    return "SwitchCase(" + canon(node.kind) + ";" + canon(node.values) + ";" + canon(node.range_start) + ";" + canon(node.range_end) + ";" + canon(node.body) + ";" + ")"
  end if
  if kind == "Switch" then
    return "Switch(" + canon(node.expr) + ";" + canon(node.cases) + ";" + canon(node.default_body) + ";" + ")"
  end if
  if kind == "StructDef" then
    return "StructDef(" + canon(node.name) + ";" + canon(node.fields) + ";" + canon(node.methods) + ";" + canon(node.field_types) + ";" + canon(node.field_optional) + ";" + canon(node.field_defaults) + ";" + canon(node.interfaces) + ";" + canon(node._extern_field_types) + ";" + canon(node.base) + ";" + canon(node.is_class) + ";" + canon(node.override_methods) + ";" + canon(node._class_ancestors) + ";" + canon(node.is_abstract) + ";" + canon(node.is_final) + ";" + canon(node.field_visibility) + ";" + canon(node.method_visibility) + ";" + canon(node.abstract_methods) + ";" + canon(node.final_methods) + ";" + canon(node.field_owners) + ";" + canon(node.method_hidden_names) + ";" + canon(node.qualified_name) + ";" + canon(node.constructor_min) + ";" + canon(node.constructor_max) + ";" + canon(node.is_binary) + ";" + ")"
  end if
  if kind == "InterfaceDef" then
    return "InterfaceDef(" + canon(node.name) + ";" + canon(node.methods) + ";" + canon(node.bases) + ";" + ")"
  end if
  if kind == "EnumDef" then
    return "EnumDef(" + canon(node.name) + ";" + canon(node.variants) + ";" + canon(node.values) + ";" + ")"
  end if
  if kind == "ExternParam" then
    return "ExternParam(" + canon(node.name) + ";" + canon(node.ty) + ";" + canon(node.is_out) + ";" + ")"
  end if
  if kind == "ExternFunctionDef" then
    return "ExternFunctionDef(" + canon(node.name) + ";" + canon(node.params) + ";" + canon(node.dll) + ";" + canon(node.symbol_name) + ";" + canon(node.ret_ty) + ";" + ")"
  end if
  return "UNKNOWN:" + kind
end function


function main(args)
  pairs = [
  ["x = 1\nvar y as int = 2\nx as int = y\nprint x+y","dynamic x=1; int y=2; checked<int> x=y; print(x+y);"],
  ["if true and not false then\n print 1\nelse if false then\n print 2\nelse\n print 3\nend if","if(true && !false){print(1);}else if(false){print(2);}else{print(3);}"],
  ["while false\n continue\nend while\nloop\n break 0\nend loop while false\nfor i=3 to 1\n print i\nend for\nfor each v in [1,2]\nprint v\nend for","while(false){continue;} do{break 0;}while(false); for(i in 3..=1){print(i);}foreach(v in [1,2]){print(v);}"],
  ["function inline synchronized f(a as int, b as int = 2) returns int\nglobal x,y\ndefer close(a)\nreturn a+b\nend function\nx=f(a=2,b=3)","inline synchronized int f(int a,int b=2){global x,y;defer close(a);return a+b;}x=f(a:2,b:3);"],
  ["function rest(values as array...)\nreturn values\nend function","dynamic rest(array ...values){return values;}"],
  ["switch x\ncase 1,2\nprint 1\nend case\ncase 3 to 5\nprint 2\nend case\ncase default\nprint 3\nend case\ncase default\nprint 4\nend case\nend switch","switch(x){case 1,2:{print(1);}case 3..=5:{print(2);}default:{print(3);}default:{print(4);}}"],
  ["x=function(a as int) returns int => a+1\ny=function(a)=>a\nz=void\nx=a is Foo < b\nx=a < b is Foo\nx=a??b??c","x=int(int a)=>a+1;y=(dynamic a)=>a;z=null;x=a is Foo < b;x=a < b is Foo;x=a??b??c;"],
  ["class Thing\npublic value as int = 2\nfunction init(v as int)\nthis.value=v\nend function\nfinal function get() returns int\nreturn this.value\nend function\nstatic function inline zero() returns int\nreturn 0\nend function\nend class\nx=Thing(2)","class Thing{public int value=2;dynamic init(int v){this.value=v;}final int get(){return this.value;}static inline int zero(){return 0;}} x=Thing(2);"],
  ["interface I\nfunction read() returns int\nend interface\nabstract class Base implements I\nabstract function read() returns int\nend class\nfinal class Child extends Base\noverride function read() returns int\nreturn 2\nend function\nend class","interface I{int read();}abstract class Base implements I{abstract int read();}final class Child extends Base{override int read(){return 2;}}"],
  ["struct Pair\nvalue as int\noperator inline +(left as Pair,right as Pair) returns Pair\nreturn Pair(left.value+right.value)\nend operator\noperator not(left as Pair) returns bool\nreturn false\nend operator\nend struct","struct Pair{int value;inline Pair operator +(Pair left,Pair right){return Pair(left.value+right.value);}bool operator !(Pair left){return false;}}"],
  ["binary struct Packet\nnumber as u32\nend struct\nbinary final class Data\nnumber as i64\nend class\nenum Color\nRed, Green=2, Blue\nend enum","binary struct Packet{u32 number;}binary final class Data{i64 number;}enum Color{Red,Green=2,Blue,}"],
  ["extern struct Record\nnumber as i32\nvalue as ptr\nend struct\nextern function native(value as i32,out result as ptr) from \"libc.so.6\" symbol \"native\" returns i32","extern struct Record{i32 number;ptr value;}extern i32 native(i32 value,out ptr result) from \"libc.so.6\" symbol \"native\";"],
  ["function bits(value as int) returns int\nreturn asm x64(in value as int,scratch tmp as int) returns int\nmov result,value\nand result,7\nend asm\nend function","int bits(int value){return asm x64<int>(in int value,scratch int tmp){mov result,value;and result,7;};}"],
  ["a as array<int> = [1]\nb as array<int> = [2]\nc=array<int>([3])\nx=16>>2\nnew=1","checked<array<int>> a=[1];checked<array<int> > b=[2];c=array<int>([3]);x=16>>2;dynamic @new=1;"],
  ["package demo\nimport utility as u\nnamespace Inner\nx=1\nfunction f(n as int) returns int\nreturn n\nend function\nend namespace","package demo;import utility as u;namespace Inner{dynamic x=1;int f(int n){return n;}}"],
  ["synchronized lock=mutex()\nsynchronized(lock)\nx=2\nend synchronized","synchronized lock=mutex();synchronized(lock){x=2;}"],
  ["async function task()\nreturn 1\nend function\niterator function values() returns int\nyield 1\nend function\nlazy iterator function sequence() returns int\nyield 2\nend function","async dynamic task(){return 1;}iterator int values(){yield 1;}lazy iterator int sequence(){yield 2;}"]
  ]
  failures = 0
  for i = 0 to len(pairs) - 1
    a = classic.parse_program(pairs[i][0], "classic.ml")
    b = modern.parse_program(pairs[i][1], "modern.ml2")
    if typeof(try(a.message)) == "string" then
      failures = failures + 1
      print "CLASSIC-ERROR " + i + ":" + a.message
    else if typeof(try(b.message)) == "string" then
      failures = failures + 1
      print "MODERN-ERROR " + i + ":" + b.message
    else
      ac = canon(a)
      bc = canon(b)
      if ac == bc then
        print "AST-PASS " + i
      else
        failures = failures + 1
        print "AST-FAIL " + i
        print ac
        print bc
      end if
    end if
  end for
  
  bad = ["checked<null> x=null;", "checked<dynamic> x=1;", "x=y is !int;", "x=y is null;", "null f(){}", "int f(null x){}", "asm x64(){&& x,y;};", "asm x64(){! x;};", "int x;", "if(true) print(1);", "print(1)", "{print(1);}", "x = void;", "x = true and false;", "x = not true;", "int f(int a, int a){}", "dynamic f(int ...x, int y){}", "@if = 2;", "x = int(a); print(1,2);", "asm x64(){mov result,1};", "x=y++;", "x=++y;", "print(x++);", "a[0]++;", "++a.field;", "for(i=0;i<5;i++,){}", "for(int i=0,dynamic j=0;i<5;i++){}", "for(i=0;i<5;int j=1){}", "for(int i;i<5;i++){}"]
  for i = 0 to len(bad) - 1
    parsed = modern.parse_program(bad[i], "bad.ml2")
    if typeof(try(parsed.message)) != "string" then
      failures = failures + 1
      print "INVALID-ACCEPTED " + i
    end if
  end for
  // Keep the focused Python frontend's complete negative grammar corpus here.
  cfor_invalid = [
    "for(i=0;i<3;i++;j++){}", "for(i=0;i<3){}", "for(i=0;i<3;i++)print(i);",
    "for(int i;i<3;i++){}", "for(int i=0,j;i<3;i++){}",
    "for(int i=0,setup();i<3;i++){}", "for(i=0,int j=1;i<3;i++){}",
    "for(i=0;i<3;int j=1){}", "for(i=0;i<3;checked<int> i=1){}",
    "for(i=0,;i<3;i++){}", "for(i=0;i<3;i++,){}",
    "for(dynamic f(){return 1;};true;){}",
    "i=0;x=i++;", "i=0;x=++i;", "call(i++);", "call(++i);",
    "for(i=0;i++<3;){}", "for(i=0;i<3;x=i++){}",
    "item.value++;", "++item.value;", "items[0]--;", "--items[0];",
    "call()++;", "++call();", "++1;", "i++ += 1;", "i++++;",
    "for(;true;asm x64(){}){break;}", "for(asm x64(){};true;){break;}",
    "for(;true;(call())){break;}", "for((call());true;){break;}", "for(;true;(tick)()){break;}",
    "for(;true;[1][0]=2){break;}", "for([1][0]=2;true;){break;}",
    "for(;true;1()){break;}", "for(;true;true()){break;}",
  ]
  for each source in cfor_invalid
    parsed = modern.parse_program(source, "bad_cfor.ml2")
    if typeof(try(parsed.message)) != "string" then
      failures = failures + 1
      print "CFOR-INVALID-ACCEPTED " + source
    end if
  end for
  increments = modern.parse_program("i++;++i;i--;--i;", "increments.ml2")
  compounds = classic.parse_program("i+=1\ni+=1\ni-=1\ni-=1", "increments.ml")
  if canon(increments) != canon(compounds) then failures = failures + 1 print "INCREMENT-AST-FAIL" end if
  classic_minus = classic.parse_program("x=5--1", "classic.ml")
  classic_spaced_minus = classic.parse_program("x=5- -1", "classic.ml")
  if canon(classic_minus) != canon(classic_spaced_minus) then failures = failures + 1 print "CLASSIC-MINUS-TOKENS-FAIL" end if
  cfor_sources = ["for(int i=0;i<5;i++){print(i);}", "for(;;){break;}", "for(i=0,j=2;i<j;++i,j--){continue;}", "for(dynamic i=0,j=2;i<j;i+=1,j-=1){}", "for(checked<int> i=0,j=2;i<j;i++){}", "for(;condition();update()){}", "for(int i=0;i<3;i++){for(int j=0;j<2;j++){continue;}}"]
  for each source in cfor_sources
    result = modern.parse_program(source, "cfor.ml2")
    again = modern.parse_program(source, "cfor.ml2")
    if typeof(try(result.message)) == "string" then
      failures = failures + 1
      print "CFOR-PARSE-FAIL " + result.message
    else if canon(result) != canon(again) then
      failures = failures + 1
      print "CFOR-HYGIENE-RESET-FAIL"
    end if
  end for
  cfor_tree = modern.parse_program("for(int i=0;i<5;i++){continue;}", "cfor.ml2")
  if typeof(try(cfor_tree.message)) != "string" then
    outer = cfor_tree[0]
    hidden = outer.then_body[1]
    loop_node = outer.then_body[2]
    if outer.node_kind != "If" or hidden.name != "$ml2_for_first_1" or loop_node.node_kind != "While" then
      failures = failures + 1
      print "CFOR-SHARED-AST-FAIL"
    end if
    if loop_node.body[1].node_kind != "If" or loop_node.body[1].then_body[0].node_kind != "Continue" then
      failures = failures + 1
      print "CFOR-CONTINUE-PRESERVATION-FAIL"
    end if
  end if
  asm_classic = classic.parse_program("asm x64(in value as int)\nend asm", "asm.ml")
  asm_modern = modern.parse_program("asm x64(in int value) {};", "asm.ml2")
  if canon(asm_classic) != canon(asm_modern) then failures = failures + 1 print "ASM-STATEMENT-FAIL" end if
  split = modern.parse_program("x = value is array<int>>2; checked<array<int>> a = [1]; y = 16 >> 2;", "split.ml2")
  spaced = classic.parse_program("x = value is array<int> > 2\na as array<int> = [1]\ny = 16 >> 2", "split.ml")
  if canon(split) != canon(spaced) then
    failures = failures + 1
    print "TYPE-CLOSER-FAIL"
  end if
  pre = modern.preprocess_compile_directives("#option bool ENABLED = true\n#if ENABLED && !false\nprint(7);\n#endif\n", "directive.ml2")
  if typeof(try(pre.message)) == "string" then
    failures = failures + 1
    print "DIRECTIVE-FAIL " + pre.message
  else
    original = "#option bool ENABLED = true\n#if ENABLED && !false\nprint(7);\n#endif\n"
    if len(pre) != len(original) then failures = failures + 1 print "DIRECTIVE-OFFSET-FAIL" end if
    parsed = modern.parse_program(pre,"directive.ml2")
    if typeof(try(parsed.message)) == "string" or len(parsed) != 1 then failures = failures + 1 print "DIRECTIVE-PARSE-FAIL" end if
  end if
  increment_directive = modern.preprocess_compile_directives("#option int COUNT = 1\n#if COUNT++\nprint(7);\n#endif\n", "directive.ml2")
  if typeof(try(increment_directive.message)) != "string" then failures = failures + 1 print "DIRECTIVE-INCREMENT-ACCEPTED" end if
  multiline = "x = \"first\n#error fake\nlast\";"
  pruned = modern.preprocess_compile_directives(multiline, "multiline.ml2")
  if typeof(try(pruned.message)) == "string" or pruned != multiline then failures = failures + 1 print "MULTILINE-STRING-FAIL" end if
  bom = "\uFEFF#option bool FLAG = true\r\n#if FLAG\r\nprint(2);\r\n#endif\r\n"
  bom_pruned = modern.preprocess_compile_directives(bom, "bom.ml2")
  if typeof(try(bom_pruned.message)) == "string" then
    failures = failures + 1
    print "BOM-DIRECTIVE-FAIL"
  else
    bom_program = modern.parse_program(bom_pruned, "bom.ml2")
    if typeof(try(bom_program.message)) == "string" or len(bom_program) != 1 or len(bom_pruned) != len(bom) then failures = failures + 1 print "BOM-PARSE-FAIL" end if
  end if
  lazy_orders = ["lazy iterator int f(){yield 1;}", "iterator lazy int f(){yield 1;}", "lazy inline iterator int f(){yield 1;}"]
  lazy_expected = classic.parse_program("lazy iterator function inline f() returns int\nyield 1\nend function", "lazy.ml")
  for each source in lazy_orders
    actual = modern.parse_program(source, "lazy.ml2")
    if typeof(try(actual.message)) == "string" then failures = failures + 1 print "LAZY-MODIFIER-FAIL" end if
  end for
  cases = modern.parse_program("switch(x){case 1,2,:{print(1);}}", "cases.ml2")
  if typeof(try(cases.message)) == "string" then failures = failures + 1 print "CASE-TRAILING-COMMA-FAIL" end if
  physical = modern.parse_program("x=\"a\r\nb\";", "literal.ml2")
  normalized = classic.parse_program("x=\"a\nb\"", "literal.ml")
  if canon(physical) != canon(normalized) then failures = failures + 1 print "CRLF-LITERAL-FAIL" end if
  escaped = modern.parse_program("x=\"a\\r\\nb\";", "escape.ml2")
  escaped_classic = classic.parse_program("x=\"a\\r\\nb\"", "escape.ml")
  if canon(escaped) != canon(escaped_classic) then failures = failures + 1 print "ESCAPED-CRLF-LITERAL-FAIL" end if
  recovered = modern.parse_program_keepgoing("x = ; y = ; print(1);", "recover.ml2", 10)
  if len(recovered.errors) != 2 or len(recovered.program) != 1 then
    failures = failures + 1
    print "RECOVERY-FAIL"
  end if
  classic_reset = classic.parse_program("if true then\n print 1\nend if\n", "classic.ml")
  if typeof(try(classic_reset.message)) == "string" then failures = failures + 1 print "DIALECT-RESET-FAIL" end if
  print "native Modern parser failures=" + failures
  return failures
end function
