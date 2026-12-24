((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
q5O(d,e,f,g,h,i,j){return new B.MJ(d,g,f,i,e,h,j)},
phq(d,e,f){var x,w,v,u,t,s
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=D.oMh(d.a,d.GZ(),e.a,e.GZ(),f)
w=A.Ig(d.d,e.d,f)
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
i1F:function i1F(d){this.a=d}},D
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[145],B)
D=c[357]
B.MJ.prototype={
Fp(d,e){var x=this,w=x.d.a4(e).B3(d),v=x.a,u=x.GZ(),t=x.aBM(d,e)
$.C()
t=t!=null?A.UY(t):null
t=new A.cPu(w,v,u,x.r,x.e,x.f,t)
t.aai()
if(v.length!==u.length)A.N(A.jU('"colors" and "colorStops" arguments must have equal length.',null))
return t},
dZ(d){return this.Fp(d,null)},
W(d){var x=this,w=x.a,v=A.aO(w).m("ba<1,f>")
w=A.aL(new A.ba(w,new B.i1F(d),v),v.m("cc.E"))
return new B.MJ(x.d,x.e,x.f,x.r,w,x.b,x.c)},
a6p(d){var x=this
return new B.MJ(x.d,x.e,x.f,x.r,A.eI(x.a.length,d,!1,y.o),x.b,x.c)},
kf(d,e){if(y.j.b(d))return B.phq(d,this,e)
return this.aqB(d,e)},
kp(d,e){if(y.j.b(d))return B.phq(this,d,e)
return this.aqC(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dl(e)!==A.b8(x))return!1
return e instanceof B.MJ&&e.d.j(0,x.d)&&e.e===x.e&&e.f===x.f&&e.r===x.r&&J.I(e.c,x.c)&&A.bA(e.a,x.a)&&A.bA(e.b,x.b)},
ga8(d){var x=this,w=A.dc(x.a),v=x.b
v=v==null?null:A.dc(v)
return A.aM(x.d,x.e,x.f,x.r,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=A.a(["center: "+x.d.N(0),"startAngle: "+A.Cg(x.e),"endAngle: "+A.Cg(x.f),"colors: "+A.aJ(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+A.aJ(v))
w.push("tileMode: "+x.r.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"SweepGradient("+C.d.an(w,", ")+")"}}
var z=a.updateTypes([])
B.i1F.prototype={
$1(d){var x=A.F(null,d,this.a)
x.toString
return x},
$S:39};(function inheritance(){var x=a.inherit
x(B.MJ,D.Ou)
x(B.i1F,A.d6)})()
A.cv(b.typeUniverse,JSON.parse('{"MJ":{"Ou":[]}}'))
var y={o:A.M("f"),h:A.M("o<m>"),j:A.M("MJ?")}};
(a=>{a["SqNVAkRyxplJDJWyx5Jp5c5Zuk8="]=a.current})($__dart_deferred_initializers__);