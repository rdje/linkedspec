Top::
 /x/ -> Done {
  items = [1,2,3]
  tail = slice(items,1)
  wide = items.slice(1,18446744073709551616)
  empty = [items.slice(3),slice(items,4,1),slice([],1,0),items.slice(0,0)]
  edges = [take(items,18446744073709551616),items.take_last(18446744073709551616),
           drop_front(items,18446744073709551616),items.drop_back(18446744073709551616)]
  return([tail,wide,empty,edges,items])
 }
Done:
 /[a-z]+/
