((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,C,A,B={eU:function eU(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},qa:function qa(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},eH:function eH(d,e){this.a=d
this.b=e},IS:function IS(d,e){this.a=d
this.b=e},
b2x(d){var x
A:{if(A.bC===d||A.bc===d||A.df===d){x=D.bL
break A}if(A.cd===d||A.cW===d||A.d0===d){x=D.iA
break A}x=null}return x},
cCs:function cCs(d,e){this.a=d
this.b=e},
Cx:function Cx(d,e,f){this.a=d
this.b=e
this.c=f},
fg0:function fg0(){}},D
J=c[1]
C=c[0]
A=c[2]
B=a.updateHolder(c[454],B)
D=c[505]
B.eU.prototype={
j(d,e){var x=this
if(e==null)return!1
return e instanceof B.eU&&e.a===x.a&&e.b===x.b&&e.c===x.c&&e.d==x.d},
ga9(d){var x=this
return C.aT(x.a,x.b,x.c,x.d,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a)},
V(d){return"RawScaleTick("+this.c+" at "+C.aO(this.b)+")"}}
B.qa.prototype={
aeh(d,e,f){var x=this,w=x.c,v=e.aYB(d,w==null?f:w),u=x.d
if(u!=null)return u.$3(d,v,e)
return x.a+v+x.b},
dl(d,e){return this.aeh(d,e,null)},
af3(d,e){var x,w,v,u,t,s=C.a([],y.c)
for(x=d.length,w=0;w<d.length;d.length===x||(0,C.z)(d),++w){v=d[w]
u=v.a
t=v.d
s.push(new B.eU(u,v.b,this.aeh(u,e,t),t))}return s},
j(d,e){var x=this
if(e==null)return!1
return e instanceof B.qa&&e.a===x.a&&e.b===x.b&&e.c==x.c&&J.J(e.d,x.d)},
ga9(d){var x=this
return C.aT(x.a,x.b,x.c,x.d,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a)},
V(d){var x,w,v=this
if(v.d!=null)x="RawChartValueFormat.custom()"
else{x=v.a
x=x.length===0?"":'prefix: "'+x+'", '
w=v.b
w=w.length===0?"":'suffix: "'+w+'", '
w="RawChartValueFormat("+x+w+"fractionDigits: "+C.aO(v.c)+")"
x=w}return x}}
B.eH.prototype={
aa(){return"RawChatStatus."+this.b}}
B.IS.prototype={
j(d,e){if(e==null)return!1
return e instanceof B.IS&&e.a===this.a&&e.b===this.b},
ga9(d){return C.aT(this.a,this.b,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a)},
V(d){var x=this.a
return this.b?"RawStatValuePart.unit("+x+")":"RawStatValuePart("+x+")"}}
B.cCs.prototype={
aa(){return"RawInput."+this.b}}
B.Cx.prototype={
cN(d){var x=this.c
if(x==null){x=d==null?this.gLc():d
x=B.b2x(x==null?C.bh():x)}return x},
jb(){return this.cN(null)},
gLc(){return null},
c8(d){var x
switch(d.a){case 0:x=this.a
break
case 1:x=this.b
break
default:x=null}return x},
Ma(d,e,f){var x=f==null?this.a:f,w=e==null?this.b:e
return new B.Cx(x,w,d==null?this.c:d)},
auC(d){return this.Ma(null,null,d)},
aWO(d,e){return this.Ma(null,d,e)},
bNr(d){return this.Ma(null,d,null)},
auz(d){return this.Ma(d,null,null)},
j(d,e){var x=this
if(e==null)return!1
return e instanceof B.Cx&&e.a.j(0,x.a)&&e.b.j(0,x.b)&&e.c==x.c&&e.gLc()==x.gLc()},
ga9(d){var x=this
return C.aT(x.a,x.b,x.c,x.gLc(),A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a)}}
B.fg0.prototype={}
var z=a.updateTypes(["m(o,fX{fractionDigits:y?})"]);(function aliases(){var x=B.Cx.prototype
x.c2k=x.Ma})();(function installTearOffs(){var x=a.installInstanceTearOff
x(B.qa.prototype,"gya",0,2,null,["$3$fractionDigits","$2"],["aeh","dl"],0,0,0)})();(function inheritance(){var x=a.mixin,w=a.inheritMany,v=a.inherit
w(C.ac,[B.eU,B.qa,B.IS,B.fg0])
w(C.hb,[B.eH,B.cCs])
v(B.Cx,B.fg0)
x(B.fg0,C.bL)})()
C.ci(b.typeUniverse,JSON.parse('{"eH":{"at":[]},"cCs":{"at":[]}}'))
var y={c:C.N("n<eU>"),h:C.N("n<m>")};(function constants(){var x=a.makeConstList
D.c3=new C.F(24,24)
D.hJ=x(["1\u6708","2\u6708","3\u6708","4\u6708","5\u6708","6\u6708","7\u6708","8\u6708","9\u6708","10\u6708","11\u6708","12\u6708"],y.h)
D.pk=x(["\u064a\u0646\u0627\u064a\u0631","\u0641\u0628\u0631\u0627\u064a\u0631","\u0645\u0627\u0631\u0633","\u0623\u0628\u0631\u064a\u0644","\u0645\u0627\u064a\u0648","\u064a\u0648\u0646\u064a\u0648","\u064a\u0648\u0644\u064a\u0648","\u0623\u063a\u0633\u0637\u0633","\u0633\u0628\u062a\u0645\u0628\u0631","\u0623\u0643\u062a\u0648\u0628\u0631","\u0646\u0648\u0641\u0645\u0628\u0631","\u062f\u064a\u0633\u0645\u0628\u0631"],y.h)
D.mm=new B.eH(0,"sending")
D.fQ=new B.eH(1,"sent")
D.e1=new B.eH(3,"read")
D.bL=new B.cCs(0,"touch")
D.iA=new B.cCs(1,"pointer")
D.dy=new B.Cx(A.hl,D.c3,null)})()};
(a=>{a["VZiFSs/1I2l4fl4UASnclSsen/c="]=a.current})($__dart_deferred_initializers__);