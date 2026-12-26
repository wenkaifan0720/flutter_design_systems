((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
pM2(d,e,f){var x,w,v,u,t
if(f<=C.d.gah(e))return C.d.gah(d)
if(f>=C.d.gb1(e))return C.d.gb1(d)
x=C.d.Gz(e,new A.nN9(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.E(w,u,(f-t)/(e[v]-t))
t.toString
return t},
oY1(d,e,f,g,h){var x,w,v=D.dlo(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aL(v,v.$ti.c)
x.$flags=1
w=x
x=B.aP(w).m("b7<1,f>")
x=B.aL(new B.b7(w,new A.nHi(d,e,f,g,h),x),x.m("cd.E"))
x.$flags=1
return new A.j00(x,w)},
pkI(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=A.oY1(d.a,d.HB(),e.a,e.HB(),f)
w=B.IF(d.d,e.d,f)
w.toString
v=B.IF(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dK(w,v,t,x.a,x.b,u)},
j00:function j00(d,e){this.a=d
this.b=e},
nN9:function nN9(d){this.a=d},
nHi:function nHi(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
OQ:function OQ(){},
dK:function dK(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
hhI:function hhI(d){this.a=d}},E,F
J=c[1]
B=c[0]
C=c[2]
D=c[399]
A=a.updateHolder(c[366],A)
E=c[424]
F=c[413]
A.j00.prototype={}
A.OQ.prototype={
HB(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.SL(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a81(d){return new A.dK(F.bT,E.bS,C.ay,B.ev(this.a.length,d,!1,y.o),this.b,this.c)},
kk(d,e){if(d==null)return this.W(e)
return null},
kv(d,e){if(d==null)return this.W(1-e)
return null},
aEp(d,e){var x=this.c
if(x==null)x=null
else x=x.aqX(d,e).a
return x}}
A.dK.prototype={
G8(d,e){var x=this
return B.ju(x.d.a5(e).BD(d),x.e.a5(e).BD(d),x.a,x.HB(),x.f,x.aEp(d,e))},
e2(d){return this.G8(d,null)},
W(d){var x=this,w=x.a,v=B.aP(w).m("b7<1,f>")
w=B.aL(new B.b7(w,new A.hhI(d),v),v.m("cd.E"))
return new A.dK(x.d,x.e,x.f,w,x.b,x.c)},
a81(d){var x=this
return new A.dK(x.d,x.e,x.f,B.ev(x.a.length,d,!1,y.o),x.b,x.c)},
kk(d,e){if(y.m.b(d))return A.pkI(d,this,e)
return this.asP(d,e)},
kv(d,e){if(y.m.b(d))return A.pkI(this,d,e)
return this.asQ(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dp(e)!==B.b3(x))return!1
return e instanceof A.dK&&e.d.j(0,x.d)&&e.e.j(0,x.e)&&e.f===x.f&&J.I(e.c,x.c)&&B.bu(e.a,x.a)&&B.bu(e.b,x.b)},
ga8(d){var x=this,w=B.dd(x.a),v=x.b
v=v==null?null:B.dd(v)
return B.aO(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=B.a(["begin: "+x.d.N(0),"end: "+x.e.N(0),"colors: "+B.aK(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aK(v))
w.push("tileMode: "+x.f.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"LinearGradient("+C.d.ao(w,", ")+")"}}
var z=a.updateTypes([])
A.nN9.prototype={
$1(d){return d<=this.a},
$S:56}
A.nHi.prototype={
$1(d){var x=this,w=B.E(A.pM2(x.a,x.b,d),A.pM2(x.c,x.d,d),x.e)
w.toString
return w},
$S:148}
A.hhI.prototype={
$1(d){var x=B.E(null,d,this.a)
x.toString
return x},
$S:37};(function aliases(){var x=A.OQ.prototype
x.asP=x.kk
x.asQ=x.kv})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.j00,A.OQ])
x(B.d5,[A.nN9,A.nHi,A.hhI])
w(A.dK,A.OQ)})()
B.cv(b.typeUniverse,JSON.parse('{"dK":{"OQ":[]}}'))
var y={o:B.M("f"),h:B.M("o<m>"),b:B.M("p"),m:B.M("dK?")}};
(a=>{a["52gDrGswF1Urc29KSbZ9K05UT0M="]=a.current})($__dart_deferred_initializers__);