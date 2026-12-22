((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
ppq(d,e,f){var x,w,v,u,t
if(f<=C.d.gag(e))return C.d.gag(d)
if(f>=C.d.gb1(e))return C.d.gb1(d)
x=C.d.Iz(e,new A.nsq(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.F(w,u,(f-t)/(e[v]-t))
t.toString
return t},
oCo(d,e,f,g,h){var x,w,v=D.dgb(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aL(v,v.$ti.c)
x.$flags=1
w=x
x=B.aO(w).m("ba<1,f>")
x=B.aL(new B.ba(w,new A.nmA(d,e,f,g,h),x),x.m("cl.E"))
x.$flags=1
return new A.iOn(x,w)},
oZP(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=A.oCo(d.a,d.GO(),e.a,e.GO(),f)
w=B.HZ(d.d,e.d,f)
w.toString
v=B.HZ(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dE(w,v,t,x.a,x.b,u)},
iOn:function iOn(d,e){this.a=d
this.b=e},
nsq:function nsq(d){this.a=d},
nmA:function nmA(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
O_:function O_(){},
dE:function dE(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
h9f:function h9f(d){this.a=d}},E,F
J=c[1]
B=c[0]
C=c[2]
D=c[384]
A=a.updateHolder(c[352],A)
E=c[409]
F=c[398]
A.iOn.prototype={}
A.O_.prototype={
GO(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.aar(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a5Z(d){return new A.dE(F.bO,E.bN,C.aA,B.eJ(this.a.length,d,!1,y.o),this.b,this.c)},
ka(d,e){if(d==null)return this.W(e)
return null},
kj(d,e){if(d==null)return this.W(1-e)
return null},
aAX(d,e){var x=this.c
if(x==null)x=null
else x=x.anW(d,e).a
return x}}
A.dE.prototype={
Fd(d,e){var x=this
return B.k9(x.d.a4(e).C4(d),x.e.a4(e).C4(d),x.a,x.GO(),x.f,x.aAX(d,e))},
dZ(d){return this.Fd(d,null)},
W(d){var x=this,w=x.a,v=B.aO(w).m("ba<1,f>")
w=B.aL(new B.ba(w,new A.h9f(d),v),v.m("cl.E"))
return new A.dE(x.d,x.e,x.f,w,x.b,x.c)},
a5Z(d){var x=this
return new A.dE(x.d,x.e,x.f,B.eJ(x.a.length,d,!1,y.o),x.b,x.c)},
ka(d,e){if(y.m.b(d))return A.oZP(d,this,e)
return this.apT(d,e)},
kj(d,e){if(y.m.b(d))return A.oZP(this,d,e)
return this.apU(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dl(e)!==B.b8(x))return!1
return e instanceof A.dE&&e.d.j(0,x.d)&&e.e.j(0,x.e)&&e.f===x.f&&J.H(e.c,x.c)&&B.bx(e.a,x.a)&&B.bx(e.b,x.b)},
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
A.nsq.prototype={
$1(d){return d<=this.a},
$S:63}
A.nmA.prototype={
$1(d){var x=this,w=B.F(A.ppq(x.a,x.b,d),A.ppq(x.c,x.d,d),x.e)
w.toString
return w},
$S:153}
A.h9f.prototype={
$1(d){var x=B.F(null,d,this.a)
x.toString
return x},
$S:39};(function aliases(){var x=A.O_.prototype
x.apT=x.ka
x.apU=x.kj})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.iOn,A.O_])
x(B.d6,[A.nsq,A.nmA,A.h9f])
w(A.dE,A.O_)})()
B.cA(b.typeUniverse,JSON.parse('{"dE":{"O_":[]}}'))
var y={o:B.M("f"),h:B.M("o<m>"),b:B.M("q"),m:B.M("dE?")}};
(a=>{a["tpZ4jzyW0iqipk5UpXTOXC/JFV0="]=a.current})($__dart_deferred_initializers__);