Top:: I {
 return([call(010), call(10), call(8), call(008), call(010Leaf), call( 010 ), call("010"), add(010,2)])
}
010: I { return("zero-padded") }
10: I { return("ten") }
8: I { return("eight") }
008: I { return("padded-eight") }
010Leaf: I { return("leaf") }
