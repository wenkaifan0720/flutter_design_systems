((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,E,A={
ryn(d,e,f){var x,w,v,u,t
if(f<=C.d.gai(e))return C.d.gai(d)
if(f>=C.d.gb3(e))return C.d.gb3(d)
x=C.d.IN(e,new A.pj7(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.G(w,u,(f-t)/(e[v]-t))
t.toString
return t},
qDv(d,e,f,g,h){var x,w,v=D.dOQ(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aF(v,v.$ti.c)
x.$flags=1
w=x
x=B.aK(w).m("bb<1,f>")
x=B.aF(new B.bb(w,new A.pcQ(d,e,f,g,h),x),x.m("c3.E"))
x.$flags=1
return new A.k_S(x,w)},
r4x(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.P(f)
if(e==null)return d.P(1-f)
x=A.qDv(d.a,d.K2(),e.a,e.K2(),f)
w=B.LW(d.d,e.d,f)
w.toString
v=B.LW(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dJ(w,v,t,x.a,x.b,u)},
k_S:function k_S(d,e){this.a=d
this.b=e},
pj7:function pj7(d){this.a=d},
pcQ:function pcQ(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
Ss:function Ss(){},
dJ:function dJ(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
i2h:function i2h(d){this.a=d}},F
J=c[1]
B=c[0]
C=c[2]
D=c[434]
E=c[459]
A=a.updateHolder(c[404],A)
F=c[448]
A.k_S.prototype={}
A.Ss.prototype={
K2(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.SA(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
acf(d){return new A.dJ(F.bM,E.bJ,C.ay,B.eK(this.a.length,d,!1,y.o),this.b,this.c)},
kX(d,e){if(d==null)return this.P(e)
return null},
l5(d,e){if(d==null)return this.P(1-e)
return null},
aKv(d,e){var x=this.c
if(x==null)x=null
else x=x.awr(d,e).a
return x}}
A.dJ.prototype={
Io(d,e){var x=this
return B.j8(x.d.a5(e).DH(d),x.e.a5(e).DH(d),x.a,x.K2(),x.f,x.aKv(d,e))},
dZ(d){return this.Io(d,null)},
P(d){var x=this,w=x.a,v=B.aK(w).m("bb<1,f>")
w=B.aF(new B.bb(w,new A.i2h(d),v),v.m("c3.E"))
return new A.dJ(x.d,x.e,x.f,w,x.b,x.c)},
acf(d){var x=this
return new A.dJ(x.d,x.e,x.f,B.eK(x.a.length,d,!1,y.o),x.b,x.c)},
kX(d,e){if(y.m.b(d))return A.r4x(d,this,e)
return this.ays(d,e)},
l5(d,e){if(y.m.b(d))return A.r4x(this,d,e)
return this.ayt(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dF(e)!==B.ba(x))return!1
return e instanceof A.dJ&&e.d.j(0,x.d)&&e.e.j(0,x.e)&&e.f===x.f&&J.I(e.c,x.c)&&B.bu(e.a,x.a)&&B.bu(e.b,x.b)},
ga8(d){var x=this,w=B.di(x.a),v=x.b
v=v==null?null:B.di(v)
return B.aS(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
S(d){var x=this,w=B.a(["begin: "+x.d.S(0),"end: "+x.e.S(0),"colors: "+B.aN(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aN(v))
w.push("tileMode: "+x.f.S(0))
v=x.c
if(v!=null)w.push("transform: "+v.S(0))
return"LinearGradient("+C.d.ar(w,", ")+")"}}
var z=a.updateTypes([])
A.pj7.prototype={
$1(d){return d<=this.a},
$S:64}
A.pcQ.prototype={
$1(d){var x=this,w=B.G(A.ryn(x.a,x.b,d),A.ryn(x.c,x.d,d),x.e)
w.toString
return w},
$S:140}
A.i2h.prototype={
$1(d){var x=B.G(null,d,this.a)
x.toString
return x},
$S:44};(function aliases(){var x=A.Ss.prototype
x.ays=x.kX
x.ayt=x.l5})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.ab,[A.k_S,A.Ss])
x(B.db,[A.pj7,A.pcQ,A.i2h])
w(A.dJ,A.Ss)})()
B.cq(b.typeUniverse,JSON.parse('{"dJ":{"Ss":[]}}'))
var y={o:B.M("f"),h:B.M("p<k>"),b:B.M("o"),m:B.M("dJ?")}};
(a=>{a["3sN9yIF7jN6x2ZvzZnW8xJQsoOI="]=a.current})($__dart_deferred_initializers__);