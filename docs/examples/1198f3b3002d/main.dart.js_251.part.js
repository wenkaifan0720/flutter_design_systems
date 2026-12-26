((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
pUA(d,e,f){var x,w,v,u,t
if(f<=C.d.gah(e))return C.d.gah(d)
if(f>=C.d.gb1(e))return C.d.gb1(d)
x=C.d.H6(e,new A.nTU(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.E(w,u,(f-t)/(e[v]-t))
t.toString
return t},
p4D(d,e,f,g,h){var x,w,v=D.dnT(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aL(v,v.$ti.c)
x.$flags=1
w=x
x=B.aP(w).m("b8<1,f>")
x=B.aL(new B.b8(w,new A.nO0(d,e,f,g,h),x),x.m("ca.E"))
x.$flags=1
return new A.j3V(x,w)},
psJ(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=A.p4D(d.a,d.Ih(),e.a,e.Ih(),f)
w=B.J8(d.d,e.d,f)
w.toString
v=B.J8(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dN(w,v,t,x.a,x.b,u)},
j3V:function j3V(d,e){this.a=d
this.b=e},
nTU:function nTU(d){this.a=d},
nO0:function nO0(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
Px:function Px(){},
dN:function dN(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
hkQ:function hkQ(d){this.a=d}},E,F
J=c[1]
B=c[0]
C=c[2]
D=c[405]
A=a.updateHolder(c[370],A)
E=c[430]
F=c[419]
A.j3V.prototype={}
A.Px.prototype={
Ih(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.Ts(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a9j(d){return new A.dN(F.bQ,E.bP,C.ay,B.ex(this.a.length,d,!1,y.o),this.b,this.c)},
kn(d,e){if(d==null)return this.W(e)
return null},
ky(d,e){if(d==null)return this.W(1-e)
return null},
aG5(d,e){var x=this.c
if(x==null)x=null
else x=x.asq(d,e).a
return x}}
A.dN.prototype={
GG(d,e){var x=this
return B.jr(x.d.a6(e).C8(d),x.e.a6(e).C8(d),x.a,x.Ih(),x.f,x.aG5(d,e))},
e3(d){return this.GG(d,null)},
W(d){var x=this,w=x.a,v=B.aP(w).m("b8<1,f>")
w=B.aL(new B.b8(w,new A.hkQ(d),v),v.m("ca.E"))
return new A.dN(x.d,x.e,x.f,w,x.b,x.c)},
a9j(d){var x=this
return new A.dN(x.d,x.e,x.f,B.ex(x.a.length,d,!1,y.o),x.b,x.c)},
kn(d,e){if(y.m.b(d))return A.psJ(d,this,e)
return this.auj(d,e)},
ky(d,e){if(y.m.b(d))return A.psJ(this,d,e)
return this.auk(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dr(e)!==B.b2(x))return!1
return e instanceof A.dN&&e.d.j(0,x.d)&&e.e.j(0,x.e)&&e.f===x.f&&J.I(e.c,x.c)&&B.bv(e.a,x.a)&&B.bv(e.b,x.b)},
ga9(d){var x=this,w=B.de(x.a),v=x.b
v=v==null?null:B.de(v)
return B.aO(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
O(d){var x=this,w=B.a(["begin: "+x.d.O(0),"end: "+x.e.O(0),"colors: "+B.aK(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aK(v))
w.push("tileMode: "+x.f.O(0))
v=x.c
if(v!=null)w.push("transform: "+v.O(0))
return"LinearGradient("+C.d.aq(w,", ")+")"}}
var z=a.updateTypes([])
A.nTU.prototype={
$1(d){return d<=this.a},
$S:56}
A.nO0.prototype={
$1(d){var x=this,w=B.E(A.pUA(x.a,x.b,d),A.pUA(x.c,x.d,d),x.e)
w.toString
return w},
$S:140}
A.hkQ.prototype={
$1(d){var x=B.E(null,d,this.a)
x.toString
return x},
$S:39};(function aliases(){var x=A.Px.prototype
x.auj=x.kn
x.auk=x.ky})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.j3V,A.Px])
x(B.d6,[A.nTU,A.nO0,A.hkQ])
w(A.dN,A.Px)})()
B.cs(b.typeUniverse,JSON.parse('{"dN":{"Px":[]}}'))
var y={o:B.M("f"),h:B.M("o<m>"),b:B.M("p"),m:B.M("dN?")}};
(a=>{a["W/BOC18Ez4x7X++4SysZAsSft/A="]=a.current})($__dart_deferred_initializers__);