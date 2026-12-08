((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
l1z(d,e,f){var x,w,v,u,t
if(f<=C.e.gal(e))return C.e.gal(d)
if(f>=C.e.gba(e))return C.e.gba(d)
x=C.e.Dl(e,new A.jI_(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.w(w,u,(f-t)/(e[v]-t))
t.toString
return t},
kxT(d,e,f,g,h){var x,w,v=D.cmc(null,null,y.b)
v.E(0,e)
v.E(0,g)
x=B.aP(v,v.$ti.c)
x.$flags=1
w=x
x=B.aJ(w).k("b5<1,e>")
x=B.aP(new B.b5(w,new A.jEt(d,e,f,g,h),x),x.k("cg.E"))
x.$flags=1
return new A.fGU(x,w)},
kNU(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.ac(f)
if(e==null)return d.ac(1-f)
x=A.kxT(d.a,d.C2(),e.a,e.C2(),f)
w=B.Bm(d.d,e.d,f)
w.toString
v=B.Bm(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dl(w,v,t,x.a,x.b,u)},
fGU:function fGU(d,e){this.a=d
this.b=e},
jI_:function jI_(d){this.a=d},
jEt:function jEt(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
Iu:function Iu(){},
dl:function dl(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
evr:function evr(d){this.a=d}},E,F
J=c[1]
B=c[0]
C=c[2]
D=c[324]
A=a.updateHolder(c[283],A)
E=c[364]
F=c[365]
A.fGU.prototype={}
A.Iu.prototype={
C2(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.XA(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
Xy(d){return new A.dl(E.bQ,F.bO,C.az,B.ek(this.a.length,d,!1,y.o),this.b,this.c)},
iN(d,e){if(d==null)return this.ac(e)
return null},
iQ(d,e){if(d==null)return this.ac(1-e)
return null},
am0(d,e){var x=this.c
if(x==null)x=null
else x=x.abl(d,e).a
return x}}
A.dl.prototype={
AG(d,e){var x=this
return B.nS(x.d.Y(e).H_(d),x.e.Y(e).H_(d),x.a,x.C2(),x.f,x.am0(d,e))},
eO(d){return this.AG(d,null)},
ac(d){var x=this,w=x.a,v=B.aJ(w).k("b5<1,e>")
w=B.aP(new B.b5(w,new A.evr(d),v),v.k("cg.E"))
return new A.dl(x.d,x.e,x.f,w,x.b,x.c)},
Xy(d){var x=this
return new A.dl(x.d,x.e,x.f,B.ek(x.a.length,d,!1,y.o),x.b,x.c)},
iN(d,e){if(y.m.b(d))return A.kNU(d,this,e)
return this.ade(d,e)},
iQ(d,e){if(y.m.b(d))return A.kNU(this,d,e)
return this.adf(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.cF(e)!==B.aS(x))return!1
return e instanceof A.dl&&e.d.i(0,x.d)&&e.e.i(0,x.e)&&e.f===x.f&&J.z(e.c,x.c)&&B.bL(e.a,x.a)&&B.bL(e.b,x.b)},
ga3(d){var x=this,w=B.cC(x.a),v=x.b
v=v==null?null:B.cC(v)
return B.aF(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
I(d){var x=this,w=B.a(["begin: "+x.d.I(0),"end: "+x.e.I(0),"colors: "+B.ax(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.ax(v))
w.push("tileMode: "+x.f.I(0))
v=x.c
if(v!=null)w.push("transform: "+v.I(0))
return"LinearGradient("+C.e.aW(w,", ")+")"}}
var z=a.updateTypes([])
A.jI_.prototype={
$1(d){return d<=this.a},
$S:56}
A.jEt.prototype={
$1(d){var x=this,w=B.w(A.l1z(x.a,x.b,d),A.l1z(x.c,x.d,d),x.e)
w.toString
return w},
$S:182}
A.evr.prototype={
$1(d){var x=B.w(null,d,this.a)
x.toString
return x},
$S:31};(function aliases(){var x=A.Iu.prototype
x.ade=x.iN
x.adf=x.iQ})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a0,[A.fGU,A.Iu])
x(B.cS,[A.jI_,A.jEt,A.evr])
w(A.dl,A.Iu)})()
B.ck(b.typeUniverse,JSON.parse('{"dl":{"Iu":[]}}'))
var y={o:B.K("e"),h:B.K("p<n>"),b:B.K("q"),m:B.K("dl?")}};
(a=>{a["jkyrBLt6ch8x3A6IKPOeagumiY0="]=a.current})($__dart_deferred_initializers__);