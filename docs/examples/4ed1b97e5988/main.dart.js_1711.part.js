((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
q75(d,e,f,g,h,i,j){return new B.MJ(d,g,f,i,e,h,j)},
piC(d,e,f){var x,w,v,u,t,s
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=D.oNv(d.a,d.GY(),e.a,e.GY(),f)
w=A.Ih(d.d,e.d,f)
w.toString
v=A.bt(d.e,e.e,f)
v.toString
v=Math.max(0,v)
u=A.bt(d.f,e.f,f)
u.toString
u=Math.max(0,u)
t=f<0.5
s=t?d.r:e.r
t=t?d.c:e.c
return new B.MJ(w,v,u,s,x.a,x.b,t)},
MJ:function MJ(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h
_.b=i
_.c=j},
i2p:function i2p(d){this.a=d}},D
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[145],B)
D=c[357]
B.MJ.prototype={
Fu(d,e){var x=this,w=x.d.a5(e).B3(d),v=x.a,u=x.GY(),t=x.aCc(d,e)
$.C()
t=t!=null?A.V2(t):null
t=new A.cPH(w,v,u,x.r,x.e,x.f,t)
t.aaC()
if(v.length!==u.length)A.N(A.jU('"colors" and "colorStops" arguments must have equal length.',null))
return t},
dZ(d){return this.Fu(d,null)},
W(d){var x=this,w=x.a,v=A.aO(w).m("be<1,f>")
w=A.aL(new A.be(w,new B.i2p(d),v),v.m("cb.E"))
return new B.MJ(x.d,x.e,x.f,x.r,w,x.b,x.c)},
a6C(d){var x=this
return new B.MJ(x.d,x.e,x.f,x.r,A.eK(x.a.length,d,!1,y.o),x.b,x.c)},
kg(d,e){if(y.j.b(d))return B.piC(d,this,e)
return this.ar0(d,e)},
kq(d,e){if(y.j.b(d))return B.piC(this,d,e)
return this.ar1(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dl(e)!==A.b7(x))return!1
return e instanceof B.MJ&&e.d.j(0,x.d)&&e.e===x.e&&e.f===x.f&&e.r===x.r&&J.I(e.c,x.c)&&A.bx(e.a,x.a)&&A.bx(e.b,x.b)},
ga8(d){var x=this,w=A.dc(x.a),v=x.b
v=v==null?null:A.dc(v)
return A.aM(x.d,x.e,x.f,x.r,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=A.a(["center: "+x.d.N(0),"startAngle: "+A.Ci(x.e),"endAngle: "+A.Ci(x.f),"colors: "+A.aJ(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+A.aJ(v))
w.push("tileMode: "+x.r.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"SweepGradient("+C.d.an(w,", ")+")"}}
var z=a.updateTypes([])
B.i2p.prototype={
$1(d){var x=A.F(null,d,this.a)
x.toString
return x},
$S:38};(function inheritance(){var x=a.inherit
x(B.MJ,D.Ox)
x(B.i2p,A.d6)})()
A.cv(b.typeUniverse,JSON.parse('{"MJ":{"Ox":[]}}'))
var y={o:A.M("f"),h:A.M("o<m>"),j:A.M("MJ?")}};
(a=>{a["si6dQ9yS3iQ9YPrpYhDBK7XyFy8="]=a.current})($__dart_deferred_initializers__);