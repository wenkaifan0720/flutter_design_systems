((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
px4(d,e,f){var x,w,v,u,t
if(f<=C.d.gah(e))return C.d.gah(d)
if(f>=C.d.gb1(e))return C.d.gb1(d)
x=C.d.IF(e,new A.nzi(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.F(w,u,(f-t)/(e[v]-t))
t.toString
return t},
oJy(d,e,f,g,h){var x,w,v=D.dhW(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aL(v,v.$ti.c)
x.$flags=1
w=x
x=B.aO(w).m("ba<1,f>")
x=B.aL(new B.ba(w,new A.nts(d,e,f,g,h),x),x.m("cc.E"))
x.$flags=1
return new A.iR1(x,w)},
p67(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=A.oJy(d.a,d.GS(),e.a,e.GS(),f)
w=B.Ib(d.d,e.d,f)
w.toString
v=B.Ib(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dF(w,v,t,x.a,x.b,u)},
iR1:function iR1(d,e){this.a=d
this.b=e},
nzi:function nzi(d){this.a=d},
nts:function nts(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
Ol:function Ol(){},
dF:function dF(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
hbB:function hbB(d){this.a=d}},E,F
J=c[1]
B=c[0]
C=c[2]
D=c[389]
A=a.updateHolder(c[356],A)
E=c[414]
F=c[403]
A.iR1.prototype={}
A.Ol.prototype={
GS(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.Xi(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a64(d){return new A.dF(F.bQ,E.bP,C.az,B.eJ(this.a.length,d,!1,y.o),this.b,this.c)},
kd(d,e){if(d==null)return this.W(e)
return null},
kn(d,e){if(d==null)return this.W(1-e)
return null},
aBk(d,e){var x=this.c
if(x==null)x=null
else x=x.aon(d,e).a
return x}}
A.dF.prototype={
Fh(d,e){var x=this
return B.kc(x.d.a4(e).Cc(d),x.e.a4(e).Cc(d),x.a,x.GS(),x.f,x.aBk(d,e))},
dZ(d){return this.Fh(d,null)},
W(d){var x=this,w=x.a,v=B.aO(w).m("ba<1,f>")
w=B.aL(new B.ba(w,new A.hbB(d),v),v.m("cc.E"))
return new A.dF(x.d,x.e,x.f,w,x.b,x.c)},
a64(d){var x=this
return new A.dF(x.d,x.e,x.f,B.eJ(x.a.length,d,!1,y.o),x.b,x.c)},
kd(d,e){if(y.m.b(d))return A.p67(d,this,e)
return this.aqd(d,e)},
kn(d,e){if(y.m.b(d))return A.p67(this,d,e)
return this.aqe(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dm(e)!==B.b8(x))return!1
return e instanceof A.dF&&e.d.j(0,x.d)&&e.e.j(0,x.e)&&e.f===x.f&&J.I(e.c,x.c)&&B.bA(e.a,x.a)&&B.bA(e.b,x.b)},
ga8(d){var x=this,w=B.dc(x.a),v=x.b
v=v==null?null:B.dc(v)
return B.aM(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=B.a(["begin: "+x.d.N(0),"end: "+x.e.N(0),"colors: "+B.aH(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aH(v))
w.push("tileMode: "+x.f.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"LinearGradient("+C.d.an(w,", ")+")"}}
var z=a.updateTypes([])
A.nzi.prototype={
$1(d){return d<=this.a},
$S:64}
A.nts.prototype={
$1(d){var x=this,w=B.F(A.px4(x.a,x.b,d),A.px4(x.c,x.d,d),x.e)
w.toString
return w},
$S:140}
A.hbB.prototype={
$1(d){var x=B.F(null,d,this.a)
x.toString
return x},
$S:37};(function aliases(){var x=A.Ol.prototype
x.aqd=x.kd
x.aqe=x.kn})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.iR1,A.Ol])
x(B.d7,[A.nzi,A.nts,A.hbB])
w(A.dF,A.Ol)})()
B.cw(b.typeUniverse,JSON.parse('{"dF":{"Ol":[]}}'))
var y={o:B.M("f"),h:B.M("o<m>"),b:B.M("q"),m:B.M("dF?")}};
(a=>{a["qmMMJVAUTFWdTHBUIUFIzHEdL0E="]=a.current})($__dart_deferred_initializers__);