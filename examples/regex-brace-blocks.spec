Top::
 I {
  return([
   matches("}", /}/),
   matches("{", /[{]/),
   matches("}", /(?:}){1}/),
   matches("/", /[\/{}]/),
   matches("x", /}/),
   /(8, 2),
   "é🦀}"
  ])
 }
 /x/
