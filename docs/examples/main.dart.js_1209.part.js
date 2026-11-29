((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,E,B={
j6u(d,e,f){var x,w,v,u,t,s
if(d==e)return d
if(d==null)return e.a7(f)
if(e==null)return d.a7(1-f)
x=D.iRR(d.a,d.zI(),e.a,e.zI(),f)
w=A.Em(d.d,e.d,f)
w.toString
v=A.bs(d.e,e.e,f)
v.toString
v=Math.max(0,v)
u=A.bs(d.f,e.f,f)
u.toString
u=Math.max(0,u)
t=f<0.5
s=t?d.r:e.r
t=t?d.c:e.c
return new B.GO(w,v,u,s,x.a,x.b,t)},
aSE:function aSE(d){this.a=d},
GO:function GO(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h
_.b=i
_.c=j},
e76:function e76(d){this.a=d}},D
J=c[1]
A=c[0]
C=c[2]
E=c[86]
B=a.updateHolder(c[74],B)
D=c[245]
B.aSE.prototype={
aqB(d,e){var x=this.a,w=Math.sin(x),v=1-Math.cos(x),u=d.gbY(),t=u.b,s=u.a,r=A.l3()
r.iw(w*t+v*s,-w*s+v*t,0,1)
r.a6s(x)
return r},
i(d,e){if(e==null)return!1
if(this===e)return!0
if(J.bU(e)!==A.aJ(this))return!1
return e instanceof B.aSE&&e.a===this.a},
ga2(d){return C.i.ga2(this.a)},
E(d){return"GradientRotation(radians: "+A.rp(this.a)+")"}}
B.GO.prototype={
yl(d,e){var x=this,w=x.d.N(e).Eo(d),v=x.a,u=x.zI(),t=x.agh(d,e)
$.K()
t=t!=null?A.MY(t):null
t=new A.bv4(w,v,u,x.r,x.e,x.f,t)
t.WD()
if(v.length!==u.length)A.O(A.hd('"colors" and "colorStops" arguments must have equal length.',null))
return t},
ft(d){return this.yl(d,null)},
a7(d){var x=this,w=x.a,v=A.aE(w).k("aX<1,e>")
w=A.aH(new A.aX(w,new B.e76(d),v),v.k("bS.E"))
return new B.GO(x.d,x.e,x.f,x.r,w,x.b,x.c)},
a43(d){var x=this
return new B.GO(x.d,x.e,x.f,x.r,A.dU(x.a.length,d,!1,y.o),x.b,x.c)},
iu(d,e){if(y.j.b(d))return B.j6u(d,this,e)
return this.a8t(d,e)},
iv(d,e){if(y.j.b(d))return B.j6u(this,d,e)
return this.a8u(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.bU(e)!==A.aJ(x))return!1
return e instanceof B.GO&&e.d.i(0,x.d)&&e.e===x.e&&e.f===x.f&&e.r===x.r&&J.B(e.c,x.c)&&A.c_(e.a,x.a)&&A.c_(e.b,x.b)},
ga2(d){var x=this,w=A.cB(x.a),v=x.b
v=v==null?null:A.cB(v)
return A.aP(x.d,x.e,x.f,x.r,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
E(d){var x=this,w=A.a(["center: "+x.d.E(0),"startAngle: "+A.rp(x.e),"endAngle: "+A.rp(x.f),"colors: "+A.ap(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+A.ap(v))
w.push("tileMode: "+x.r.E(0))
v=x.c
if(v!=null)w.push("transform: "+v.E(0))
return"SweepGradient("+C.c.aM(w,", ")+")"}}
var z=a.updateTypes([])
B.e76.prototype={
$1(d){var x=A.D(null,d,this.a)
x.toString
return x},
$S:32};(function inheritance(){var x=a.inherit
x(B.aSE,E.bHx)
x(B.GO,D.CC)
x(B.e76,A.cj)})()
A.bO(b.typeUniverse,JSON.parse('{"GO":{"CC":[]}}'))
var y={o:A.G("e"),h:A.G("o<n>"),j:A.G("GO?")}};
(a=>{a["0upccqjUVvPzkwV5N4lVyXTZJKc="]=a.current})($__dart_deferred_initializers__);