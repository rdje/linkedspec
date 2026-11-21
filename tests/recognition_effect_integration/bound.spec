Top:: I {
 tx=recognition_checkpoint();
 matched=recognize_once(tx,call(Child));
 if(matched) {
  payload=recognition_commit(tx);
  return(array(1,payload,cursor_pos()))
 } else {
  recognition_rollback(tx);
  return(array(0,undef,cursor_pos()))
 }
}
Child:AND
 I { return(0) }
 /p/
