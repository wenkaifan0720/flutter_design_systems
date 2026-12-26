((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
pNn(d,e,f){var x,w,v,u,t
if(f<=C.d.gah(e))return C.d.gah(d)
if(f>=C.d.gb1(e))return C.d.gb1(d)
x=C.d.GB(e,new A.nOd(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.E(w,u,(f-t)/(e[v]-t))
t.toString
return t},
oZb(d,e,f,g,h){var x,w,v=D.dlG(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aL(v,v.$ti.c)
x.$flags=1
w=x
x=B.aP(w).m("b7<1,f>")
x=B.aL(new B.b7(w,new A.nIm(d,e,f,g,h),x),x.m("cb.E"))
x.$flags=1
return new A.j0J(x,w)},
plY(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=A.oZb(d.a,d.HD(),e.a,e.HD(),f)
w=B.IJ(d.d,e.d,f)
w.toString
v=B.IJ(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dK(w,v,t,x.a,x.b,u)},
j0J:function j0J(d,e){this.a=d
this.b=e},
nOd:function nOd(d){this.a=d},
nIm:function nIm(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
OV:function OV(){},
dK:function dK(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
hig:function hig(d){this.a=d}},E,F
J=c[1]
B=c[0]
C=c[2]
D=c[399]
A=a.updateHolder(c[366],A)
E=c[424]
F=c[413]
A.j0J.prototype={}
A.OV.prototype={
HD(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.ST(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a87(d){return new A.dK(F.bT,E.bS,C.ay,B.ev(this.a.length,d,!1,y.o),this.b,this.c)},
kl(d,e){if(d==null)return this.W(e)
return null},
kw(d,e){if(d==null)return this.W(1-e)
return null},
aEB(d,e){var x=this.c
if(x==null)x=null
else x=x.ar4(d,e).a
return x}}
A.dK.prototype={
Ga(d,e){var x=this
return B.jm(x.d.a6(e).BI(d),x.e.a6(e).BI(d),x.a,x.HD(),x.f,x.aEB(d,e))},
e2(d){return this.Ga(d,null)},
W(d){var x=this,w=x.a,v=B.aP(w).m("b7<1,f>")
w=B.aL(new B.b7(w,new A.hig(d),v),v.m("cb.E"))
return new A.dK(x.d,x.e,x.f,w,x.b,x.c)},
a87(d){var x=this
return new A.dK(x.d,x.e,x.f,B.ev(x.a.length,d,!1,y.o),x.b,x.c)},
kl(d,e){if(y.m.b(d))return A.plY(d,this,e)
return this.asZ(d,e)},
kw(d,e){if(y.m.b(d))return A.plY(this,d,e)
return this.at_(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dq(e)!==B.b4(x))return!1
return e instanceof A.dK&&e.d.j(0,x.d)&&e.e.j(0,x.e)&&e.f===x.f&&J.I(e.c,x.c)&&B.bu(e.a,x.a)&&B.bu(e.b,x.b)},
ga8(d){var x=this,w=B.de(x.a),v=x.b
v=v==null?null:B.de(v)
return B.aO(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
O(d){var x=this,w=B.a(["begin: "+x.d.O(0),"end: "+x.e.O(0),"colors: "+B.aK(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aK(v))
w.push("tileMode: "+x.f.O(0))
v=x.c
if(v!=null)w.push("transform: "+v.O(0))
return"LinearGradient("+C.d.ap(w,", ")+")"}}
var z=a.updateTypes([])
A.nOd.prototype={
$1(d){return d<=this.a},
$S:56}
A.nIm.prototype={
$1(d){var x=this,w=B.E(A.pNn(x.a,x.b,d),A.pNn(x.c,x.d,d),x.e)
w.toString
return w},
$S:146}
A.hig.prototype={
$1(d){var x=B.E(null,d,this.a)
x.toString
return x},
$S:40};(function aliases(){var x=A.OV.prototype
x.asZ=x.kl
x.at_=x.kw})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.j0J,A.OV])
x(B.d5,[A.nOd,A.nIm,A.hig])
w(A.dK,A.OV)})()
B.cv(b.typeUniverse,JSON.parse('{"dK":{"OV":[]}}'))
var y={o:B.M("f"),h:B.M("o<m>"),b:B.M("p"),m:B.M("dK?")}};
(a=>{a["A7QyLQWgVyzkKtidT0Rori1UXd4="]=a.current})($__dart_deferred_initializers__);