((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,E,A={
u_b(d,e,f){var x,w,v,u,t
if(f<=C.d.gah(e))return C.d.gah(d)
if(f>=C.d.gb5(e))return C.d.gb5(d)
x=C.d.JF(e,new A.qyF(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.H(w,u,(f-t)/(e[v]-t))
t.toString
return t},
t08(d,e,f,g,h){var x,w,v=D.ea8(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aD(v,v.$ti.c)
x.$flags=1
w=x
x=B.aL(w).n("bd<1,h>")
x=B.aD(new B.bd(w,new A.qs8(d,e,f,g,h),x),x.n("bR.E"))
x.$flags=1
return new A.kM0(x,w)},
ttw(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.O(f)
if(e==null)return d.O(1-f)
x=A.t08(d.a,d.KY(),e.a,e.KY(),f)
w=B.Nv(d.d,e.d,f)
w.toString
v=B.Nv(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.ds(w,v,t,x.a,x.b,u)},
kM0:function kM0(d,e){this.a=d
this.b=e},
qyF:function qyF(d){this.a=d},
qs8:function qs8(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
Uq:function Uq(){},
ds:function ds(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
iBT:function iBT(d){this.a=d}},F
J=c[1]
B=c[0]
C=c[2]
D=c[457]
E=c[482]
A=a.updateHolder(c[426],A)
F=c[471]
A.kM0.prototype={}
A.Uq.prototype={
KY(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.UA(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
aeo(d){return new A.ds(F.bD,E.by,C.ax,B.eV(this.a.length,d,!1,y.o),this.b,this.c)},
lp(d,e){if(d==null)return this.O(e)
return null},
lB(d,e){if(d==null)return this.O(1-e)
return null},
aOa(d,e){var x=this.c
if(x==null)x=null
else x=x.azu(d,e).a
return x}}
A.ds.prototype={
Je(d,e){var x=this
return B.jC(x.d.a5(e).CP(d),x.e.a5(e).CP(d),x.a,x.KY(),x.f,x.aOa(d,e))},
dK(d){return this.Je(d,null)},
O(d){var x=this,w=x.a,v=B.aL(w).n("bd<1,h>")
w=B.aD(new B.bd(w,new A.iBT(d),v),v.n("bR.E"))
return new A.ds(x.d,x.e,x.f,w,x.b,x.c)},
aeo(d){var x=this
return new A.ds(x.d,x.e,x.f,B.eV(x.a.length,d,!1,y.o),x.b,x.c)},
lp(d,e){if(y.m.b(d))return A.ttw(d,this,e)
return this.aBx(d,e)},
lB(d,e){if(y.m.b(d))return A.ttw(this,d,e)
return this.aBy(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dN(e)!==B.bi(x))return!1
return e instanceof A.ds&&e.d.j(0,x.d)&&e.e.j(0,x.e)&&e.f===x.f&&J.J(e.c,x.c)&&B.bp(e.a,x.a)&&B.bp(e.b,x.b)},
ga9(d){var x=this,w=B.dj(x.a),v=x.b
v=v==null?null:B.dj(v)
return B.aT(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
V(d){var x=this,w=B.a(["begin: "+x.d.V(0),"end: "+x.e.V(0),"colors: "+B.aO(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aO(v))
w.push("tileMode: "+x.f.V(0))
v=x.c
if(v!=null)w.push("transform: "+v.V(0))
return"LinearGradient("+C.d.ar(w,", ")+")"}}
var z=a.updateTypes([])
A.qyF.prototype={
$1(d){return d<=this.a},
$S:70}
A.qs8.prototype={
$1(d){var x=this,w=B.H(A.u_b(x.a,x.b,d),A.u_b(x.c,x.d,d),x.e)
w.toString
return w},
$S:112}
A.iBT.prototype={
$1(d){var x=B.H(null,d,this.a)
x.toString
return x},
$S:45};(function aliases(){var x=A.Uq.prototype
x.aBx=x.lp
x.aBy=x.lB})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.ac,[A.kM0,A.Uq])
x(B.db,[A.qyF,A.qs8,A.iBT])
w(A.ds,A.Uq)})()
B.ci(b.typeUniverse,JSON.parse('{"ds":{"Uq":[]}}'))
var y={o:B.N("h"),h:B.N("n<m>"),b:B.N("o"),m:B.N("ds?")}};
(a=>{a["u1Kht58bCarhRzZiE+Rwqgrf078="]=a.current})($__dart_deferred_initializers__);