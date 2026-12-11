IndexedEmpty::|
 -> Child[1]

UnindexedEmpty:|
 -> Child

NamedEmpty:|
 -> Child[second]

ExplicitParent:|
 -> Child[1] { return(call(Child)) }

ParentEnd:|
 -> Child[1]
 E { return(cat("parent-", retv)) }

RepeatedEmpty:OR{1}
 -> Child[1]

Child:OR
 /a/
 second=/b/
 -> Child[0] { return("edge") }
 E { return("exit") }
