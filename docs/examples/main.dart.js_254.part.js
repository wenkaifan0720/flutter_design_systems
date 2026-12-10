((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
l6c(d,e,f){var x,w,v,u,t
if(f<=C.e.gaj(e))return C.e.gaj(d)
if(f>=C.e.gba(e))return C.e.gba(d)
x=C.e.Ds(e,new A.jMa(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.w(w,u,(f-t)/(e[v]-t))
t.toString
return t},
kCm(d,e,f,g,h){var x,w,v=D.cne(null,null,y.b)
v.F(0,e)
v.F(0,g)
x=B.aQ(v,v.$ti.c)
x.$flags=1
w=x
x=B.aI(w).k("b5<1,e>")
x=B.aQ(new B.b5(w,new A.jIE(d,e,f,g,h),x),x.k("ch.E"))
x.$flags=1
return new A.fJT(x,w)},
kSs(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.aa(f)
if(e==null)return d.aa(1-f)
x=A.kCm(d.a,d.C8(),e.a,e.C8(),f)
w=B.Bx(d.d,e.d,f)
w.toString
v=B.Bx(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dn(w,v,t,x.a,x.b,u)},
fJT:function fJT(d,e){this.a=d
this.b=e},
jMa:function jMa(d){this.a=d},
jIE:function jIE(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
IF:function IF(){},
dn:function dn(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
exL:function exL(d){this.a=d}},E,F
J=c[1]
B=c[0]
C=c[2]
D=c[325]
A=a.updateHolder(c[284],A)
E=c[367]
F=c[368]
A.fJT.prototype={}
A.IF.prototype={
C8(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.XZ(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
XE(d){return new A.dn(E.bQ,F.bL,C.ay,B.em(this.a.length,d,!1,y.o),this.b,this.c)},
iP(d,e){if(d==null)return this.aa(e)
return null},
iS(d,e){if(d==null)return this.aa(1-e)
return null},
ami(d,e){var x=this.c
if(x==null)x=null
else x=x.abw(d,e).a
return x}}
A.dn.prototype={
AK(d,e){var x=this
return B.nI(x.d.V(e).H1(d),x.e.V(e).H1(d),x.a,x.C8(),x.f,x.ami(d,e))},
eO(d){return this.AK(d,null)},
aa(d){var x=this,w=x.a,v=B.aI(w).k("b5<1,e>")
w=B.aQ(new B.b5(w,new A.exL(d),v),v.k("ch.E"))
return new A.dn(x.d,x.e,x.f,w,x.b,x.c)},
XE(d){var x=this
return new A.dn(x.d,x.e,x.f,B.em(x.a.length,d,!1,y.o),x.b,x.c)},
iP(d,e){if(y.m.b(d))return A.kSs(d,this,e)
return this.adp(d,e)},
iS(d,e){if(y.m.b(d))return A.kSs(this,d,e)
return this.adq(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.cG(e)!==B.aS(x))return!1
return e instanceof A.dn&&e.d.i(0,x.d)&&e.e.i(0,x.e)&&e.f===x.f&&J.z(e.c,x.c)&&B.bM(e.a,x.a)&&B.bM(e.b,x.b)},
ga3(d){var x=this,w=B.cD(x.a),v=x.b
v=v==null?null:B.cD(v)
return B.aF(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
I(d){var x=this,w=B.a(["begin: "+x.d.I(0),"end: "+x.e.I(0),"colors: "+B.ay(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.ay(v))
w.push("tileMode: "+x.f.I(0))
v=x.c
if(v!=null)w.push("transform: "+v.I(0))
return"LinearGradient("+C.e.aU(w,", ")+")"}}
var z=a.updateTypes([])
A.jMa.prototype={
$1(d){return d<=this.a},
$S:57}
A.jIE.prototype={
$1(d){var x=this,w=B.w(A.l6c(x.a,x.b,d),A.l6c(x.c,x.d,d),x.e)
w.toString
return w},
$S:195}
A.exL.prototype={
$1(d){var x=B.w(null,d,this.a)
x.toString
return x},
$S:31};(function aliases(){var x=A.IF.prototype
x.adp=x.iP
x.adq=x.iS})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a0,[A.fJT,A.IF])
x(B.cT,[A.jMa,A.jIE,A.exL])
w(A.dn,A.IF)})()
B.cl(b.typeUniverse,JSON.parse('{"dn":{"IF":[]}}'))
var y={o:B.K("e"),h:B.K("p<o>"),b:B.K("q"),m:B.K("dn?")}};
(a=>{a["eugrmBLCtpmZ1TLFmnfu4V+6y+A="]=a.current})($__dart_deferred_initializers__);