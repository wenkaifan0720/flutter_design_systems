((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
pzN(d,e,f){var x,w,v,u,t
if(f<=C.d.gah(e))return C.d.gah(d)
if(f>=C.d.gb1(e))return C.d.gb1(d)
x=C.d.IM(e,new A.nBN(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.F(w,u,(f-t)/(e[v]-t))
t.toString
return t},
oMh(d,e,f,g,h){var x,w,v=D.diq(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aL(v,v.$ti.c)
x.$flags=1
w=x
x=B.aO(w).m("ba<1,f>")
x=B.aL(new B.ba(w,new A.nvY(d,e,f,g,h),x),x.m("cc.E"))
x.$flags=1
return new A.iTn(x,w)},
p8W(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=A.oMh(d.a,d.GZ(),e.a,e.GZ(),f)
w=B.Ig(d.d,e.d,f)
w.toString
v=B.Ig(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dF(w,v,t,x.a,x.b,u)},
iTn:function iTn(d,e){this.a=d
this.b=e},
nBN:function nBN(d){this.a=d},
nvY:function nvY(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
Ou:function Ou(){},
dF:function dF(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
hck:function hck(d){this.a=d}},E,F
J=c[1]
B=c[0]
C=c[2]
D=c[391]
A=a.updateHolder(c[357],A)
E=c[416]
F=c[405]
A.iTn.prototype={}
A.Ou.prototype={
GZ(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.Xs(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a6p(d){return new A.dF(F.bS,E.bR,C.az,B.eI(this.a.length,d,!1,y.o),this.b,this.c)},
kf(d,e){if(d==null)return this.W(e)
return null},
kp(d,e){if(d==null)return this.W(1-e)
return null},
aBM(d,e){var x=this.c
if(x==null)x=null
else x=x.aoL(d,e).a
return x}}
A.dF.prototype={
Fp(d,e){var x=this
return B.kc(x.d.a4(e).B3(d),x.e.a4(e).B3(d),x.a,x.GZ(),x.f,x.aBM(d,e))},
dZ(d){return this.Fp(d,null)},
W(d){var x=this,w=x.a,v=B.aO(w).m("ba<1,f>")
w=B.aL(new B.ba(w,new A.hck(d),v),v.m("cc.E"))
return new A.dF(x.d,x.e,x.f,w,x.b,x.c)},
a6p(d){var x=this
return new A.dF(x.d,x.e,x.f,B.eI(x.a.length,d,!1,y.o),x.b,x.c)},
kf(d,e){if(y.m.b(d))return A.p8W(d,this,e)
return this.aqB(d,e)},
kp(d,e){if(y.m.b(d))return A.p8W(this,d,e)
return this.aqC(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dl(e)!==B.b8(x))return!1
return e instanceof A.dF&&e.d.j(0,x.d)&&e.e.j(0,x.e)&&e.f===x.f&&J.I(e.c,x.c)&&B.bA(e.a,x.a)&&B.bA(e.b,x.b)},
ga8(d){var x=this,w=B.dc(x.a),v=x.b
v=v==null?null:B.dc(v)
return B.aM(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=B.a(["begin: "+x.d.N(0),"end: "+x.e.N(0),"colors: "+B.aJ(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aJ(v))
w.push("tileMode: "+x.f.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"LinearGradient("+C.d.an(w,", ")+")"}}
var z=a.updateTypes([])
A.nBN.prototype={
$1(d){return d<=this.a},
$S:64}
A.nvY.prototype={
$1(d){var x=this,w=B.F(A.pzN(x.a,x.b,d),A.pzN(x.c,x.d,d),x.e)
w.toString
return w},
$S:148}
A.hck.prototype={
$1(d){var x=B.F(null,d,this.a)
x.toString
return x},
$S:39};(function aliases(){var x=A.Ou.prototype
x.aqB=x.kf
x.aqC=x.kp})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.iTn,A.Ou])
x(B.d6,[A.nBN,A.nvY,A.hck])
w(A.dF,A.Ou)})()
B.cv(b.typeUniverse,JSON.parse('{"dF":{"Ou":[]}}'))
var y={o:B.M("f"),h:B.M("o<m>"),b:B.M("q"),m:B.M("dF?")}};
(a=>{a["Y5z/0aeWGjVL1bJA+JoYgUUu9Ak="]=a.current})($__dart_deferred_initializers__);