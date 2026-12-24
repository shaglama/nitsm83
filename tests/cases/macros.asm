MACRO m0
 PRINTLN "m0 ", _NARG, " \#"
ENDM
 m0
 m0 1
 m0 1, 2 , 3
 m0 "a,b", (1,2), c\,d
 m0 a b  c , , x
 m0 , 
 m0 1,
 m0 \
  x, \
  y
MACRO rec
 IF _NARG > 0
  PRINTLN "\1 of ", _NARG
  SHIFT
  rec \#
 ENDC
ENDM
 rec 1, 2, 3
MACRO uniq
.l\@: 
 PRINTLN "\@"
 REPT 2
  PRINTLN "in \@"
 ENDR
 PRINTLN "\@"
ENDM
SECTION "x", ROM0
Top:
 uniq
 uniq
MACRO big
 PRINTLN "\<10> \<-1> \<_NARG> \9"
 DEF i = 3
 PRINTLN "\<i>"
 PRINTLN "\<{d:i}>"
ENDM
 big 1,2,3,4,5,6,7,8,9,ten,eleven
 REPT 3
  nop
 ENDR
 FOR V, 5
  db V
 ENDR
 FOR V, 2, 11, 3
  PRINTLN "{d:V}"
  IF V == 5
   BREAK
  ENDC
 ENDR
 PRINTLN "{d:V}"
 FOR V, 5, 0, -2
  PRINT "{d:V} "
 ENDR
 PRINTLN "{d:V}"
DEF E1 EQUS "nop\n nop\n"
 E1
DEF defm EQUS "MACRO inner\nPRINTLN \"inner \\1\"\nENDM"
 defm
 inner 7
MACRO outer
 m0 \1, [\2]
 FOR K, _NARG
  FOR J, 2
   PRINTLN "{d:K}{d:J} \1"
  ENDR
 ENDR
ENDM
 outer a, b
 IF 0
  IF 1
   PRINTLN "bad"
  ELSE
   PRINTLN "bad"
  ENDC
 ELIF 0
  PRINTLN "bad"
 ELIF 1
  PRINTLN "good"
 ELIF 1
  PRINTLN "bad"
 ELSE
  PRINTLN "bad"
 ENDC
 IF 0 ; ENDC
 ; ENDC
 /* ENDC */ PRINTLN "bad ENDC"
 ENDC
MACRO argstr
 PRINTLN \1
 db \1
ENDM
 argstr "tab\t{d:i}\n"
 argstr "x;y"
