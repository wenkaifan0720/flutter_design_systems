((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
pr_(d,e,f){var x,w,v,u,t
if(f<=C.d.gag(e))return C.d.gag(d)
if(f>=C.d.gb1(e))return C.d.gb1(d)
x=C.d.IA(e,new A.ntT(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.F(w,u,(f-t)/(e[v]-t))
t.toString
return t},
oDV(d,e,f,g,h){var x,w,v=D.dgw(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aL(v,v.$ti.c)
x.$flags=1
w=x
x=B.aP(w).m("bb<1,f>")
x=B.aL(new B.bb(w,new A.no2(d,e,f,g,h),x),x.m("cl.E"))
x.$flags=1
return new A.iP1(x,w)},
p0n(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=A.oDV(d.a,d.GO(),e.a,e.GO(),f)
w=B.I4(d.d,e.d,f)
w.toString
v=B.I4(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dE(w,v,t,x.a,x.b,u)},
iP1:function iP1(d,e){this.a=d
this.b=e},
ntT:function ntT(d){this.a=d},
no2:function no2(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
O6:function O6(){},
dE:function dE(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
h9Q:function h9Q(d){this.a=d}},E,F
J=c[1]
B=c[0]
C=c[2]
D=c[389]
A=a.updateHolder(c[357],A)
E=c[414]
F=c[403]
A.iP1.prototype={}
A.O6.prototype={
GO(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.a2X(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a60(d){return new A.dE(F.bP,E.bO,C.aA,B.eJ(this.a.length,d,!1,y.o),this.b,this.c)},
kc(d,e){if(d==null)return this.W(e)
return null},
km(d,e){if(d==null)return this.W(1-e)
return null},
aB1(d,e){var x=this.c
if(x==null)x=null
else x=x.anZ(d,e).a
return x}}
A.dE.prototype={
Fd(d,e){var x=this
return B.kb(x.d.a4(e).C6(d),x.e.a4(e).C6(d),x.a,x.GO(),x.f,x.aB1(d,e))},
dZ(d){return this.Fd(d,null)},
W(d){var x=this,w=x.a,v=B.aP(w).m("bb<1,f>")
w=B.aL(new B.bb(w,new A.h9Q(d),v),v.m("cl.E"))
return new A.dE(x.d,x.e,x.f,w,x.b,x.c)},
a60(d){var x=this
return new A.dE(x.d,x.e,x.f,B.eJ(x.a.length,d,!1,y.o),x.b,x.c)},
kc(d,e){if(y.m.b(d))return A.p0n(d,this,e)
return this.apW(d,e)},
km(d,e){if(y.m.b(d))return A.p0n(this,d,e)
return this.apX(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dl(e)!==B.ba(x))return!1
return e instanceof A.dE&&e.d.j(0,x.d)&&e.e.j(0,x.e)&&e.f===x.f&&J.H(e.c,x.c)&&B.by(e.a,x.a)&&B.by(e.b,x.b)},
ga8(d){var x=this,w=B.da(x.a),v=x.b
v=v==null?null:B.da(v)
return B.aM(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=B.a(["begin: "+x.d.N(0),"end: "+x.e.N(0),"colors: "+B.aH(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aH(v))
w.push("tileMode: "+x.f.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"LinearGradient("+C.d.an(w,", ")+")"}}
var z=a.updateTypes([])
A.ntT.prototype={
$1(d){return d<=this.a},
$S:62}
A.no2.prototype={
$1(d){var x=this,w=B.F(A.pr_(x.a,x.b,d),A.pr_(x.c,x.d,d),x.e)
w.toString
return w},
$S:155}
A.h9Q.prototype={
$1(d){var x=B.F(null,d,this.a)
x.toString
return x},
$S:37};(function aliases(){var x=A.O6.prototype
x.apW=x.kc
x.apX=x.km})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.iP1,A.O6])
x(B.d6,[A.ntT,A.no2,A.h9Q])
w(A.dE,A.O6)})()
B.cw(b.typeUniverse,JSON.parse('{"dE":{"O6":[]}}'))
var y={o:B.M("f"),h:B.M("o<m>"),b:B.M("q"),m:B.M("dE?")}};
(a=>{a["/NF89aWiLvQ7Rw3Y6IJr/e5jjB8="]=a.current})($__dart_deferred_initializers__);