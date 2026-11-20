Top::
 /x/ -> Done {
  zero = cat();
  one = cat("a");
  two = cat("a", "b");
  many = cat("é", "🦀", true, 2);
  empty = cat("", "");
  null_part = cat("a", undef);
  array_part = cat("a", []);
  hash_part = cat("a", {});
  block_part = cat("a", {|value| return(value) });

  changed = 0;
  invalid = cat(changed = 1);
  cat(changed = 2);

  order = "";
  valid = cat({ order = cat(order, "L"); "a" }, { order = cat(order, "R"); "b" });
  valid_order = order;
  order = "";
  rejected = cat({ order = cat(order, "L"); undef }, { order = cat(order, "R"); "b" });

  cat = {|value| return("shadow") };
  shadow = cat("a");
  return([zero, one, two, many, empty, null_part, array_part, hash_part, block_part,
          [invalid, changed], [valid, valid_order], [rejected, order], shadow]);
 }
Done: /y/
