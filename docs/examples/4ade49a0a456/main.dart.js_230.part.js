((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,E,A={
w7o(d,e,f){var x,w,v,u,t
if(f<=C.d.gag(e))return C.d.gag(d)
if(f>=C.d.gbg(e))return C.d.gbg(d)
x=C.d.K5(e,new A.toL(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.H(w,u,(f-t)/(e[v]-t))
t.toString
return t},
vat(d,e,f,g,h){var x,w,v=D.d5t(null,null,y.b)
v.F(0,e)
v.F(0,g)
x=B.ao(v,v.$ti.c)
x.$flags=1
w=x
x=B.aH(w).m("bB<1,f>")
x=B.ao(new B.bB(w,new A.thI(d,e,f,g,h),x),x.m("bV.E"))
x.$flags=1
return new A.mAs(x,w)},
vF1(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.R(f)
if(e==null)return d.R(1-f)
x=A.vat(d.a,d.O5(),e.a,e.O5(),f)
w=B.OV(d.d,e.d,f)
w.toString
v=B.OV(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.d4(w,v,t,x.a,x.b,u)},
mAs:function mAs(d,e){this.a=d
this.b=e},
toL:function toL(d){this.a=d},
thI:function thI(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
VS:function VS(){},
d4:function d4(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
k2q:function k2q(d){this.a=d}},F
J=c[1]
B=c[0]
C=c[2]
D=c[464]
E=c[480]
A=a.updateHolder(c[455],A)
F=c[475]
A.mAs.prototype={}
A.VS.prototype={
O5(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.SD(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
aj0(d){return new A.d4(F.bI,E.bG,C.av,B.fc(this.a.length,d,!1,y.o),this.b,this.c)},
ll(d,e){if(d==null)return this.R(e)
return null},
lu(d,e){if(d==null)return this.R(1-e)
return null},
aUW(d,e){var x=this.c
if(x==null)x=null
else x=x.aFd(d,e).a
return x}}
A.d4.prototype={
Gc(d,e){var x=this
return B.kJ(x.d.a7(e).F7(d),x.e.a7(e).F7(d),x.a,x.O5(),x.f,x.aUW(d,e))},
dF(d){return this.Gc(d,null)},
R(d){var x=this,w=x.a,v=B.aH(w).m("bB<1,f>")
w=B.ao(new B.bB(w,new A.k2q(d),v),v.m("bV.E"))
return new A.d4(x.d,x.e,x.f,w,x.b,x.c)},
aj0(d){var x=this
return new A.d4(x.d,x.e,x.f,B.fc(x.a.length,d,!1,y.o),x.b,x.c)},
ll(d,e){if(y.m.b(d))return A.vF1(d,this,e)
return this.aHh(d,e)},
lu(d,e){if(y.m.b(d))return A.vF1(this,d,e)
return this.aHi(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.el(e)!==B.bq(x))return!1
return e instanceof A.d4&&e.d.i(0,x.d)&&e.e.i(0,x.e)&&e.f===x.f&&J.J(e.c,x.c)&&B.br(e.a,x.a)&&B.br(e.b,x.b)},
gae(d){var x=this,w=B.dw(x.a),v=x.b
v=v==null?null:B.dw(v)
return B.aU(x.d,x.e,x.f,x.c,w,v,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b)},
Y(d){var x=this,w=B.a(["begin: "+x.d.Y(0),"end: "+x.e.Y(0),"colors: "+B.aS(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aS(v))
w.push("tileMode: "+x.f.Y(0))
v=x.c
if(v!=null)w.push("transform: "+v.Y(0))
return"LinearGradient("+C.d.af(w,", ")+")"}}
var z=a.updateTypes([])
A.toL.prototype={
$1(d){return d<=this.a},
$S:71}
A.thI.prototype={
$1(d){var x=this,w=B.H(A.w7o(x.a,x.b,d),A.w7o(x.c,x.d,d),x.e)
w.toString
return w},
$S:110}
A.k2q.prototype={
$1(d){var x=B.H(null,d,this.a)
x.toString
return x},
$S:47};(function aliases(){var x=A.VS.prototype
x.aHh=x.ll
x.aHi=x.lu})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.ah,[A.mAs,A.VS])
x(B.ds,[A.toL,A.thI,A.k2q])
w(A.d4,A.VS)})()
B.cL(b.typeUniverse,JSON.parse('{"d4":{"VS":[]}}'))
var y={o:B.O("f"),h:B.O("n<l>"),b:B.O("o"),m:B.O("d4?")}};
(a=>{a["S13loXXQLcVB/Gfd2uLE8lFPnvY="]=a.current})($__dart_deferred_initializers__);