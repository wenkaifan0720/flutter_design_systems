((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,A={
jEU(d,e,f,g){var x,w,v
if(!isFinite(g)||A.uMa(d))return!0
x=g-f-e+0.01
w=e*2<=g
v=A.u5u(d,!0,!1)
if(v>x)return w&&v>g
return w||A.u5u(d,!0,!0)<=x},
uMa(d){var x={}
if(y.d.b(d))return!0
x.a=!1
d.ei(new A.jER(x))
return x.a},
u5u(d,e,f){var x,w,v,u,t,s,r,q,p={}
if(d instanceof B.o0){x=!e
if(x&&!f)return 0
w=d.O
v=w.Q
A:{if(v==null){u=d.b6===C.a1
break A}u=v===1
break A}if(!u)return d.a0(C.aV,1/0,d.gb3())
if(x)return 0
x=w.e
x.toString
u=w.w
u.toString
t=w.x
s=B.cj(null,w.z,null,w.as,x,C.Z,u,null,t,C.M)
w=w.e
w.toString
s.A1(B.f1(A.vMc(w),C.bnH,!1,y.h))
s.aY()
r=s.b.a.c.guw()
s.m()
return r}q=d instanceof B.A9&&d.O===C.x
p.a=p.b=0
p.c=!0
d.ei(new A.jES(p,e,q,f))
if(q)return p.b
return Math.max(p.b,d.a0(C.aV,1/0,d.gb3())-p.a)},
vMc(d){var x={}
x.a=0
d.ei(new A.jET(x))
return x.a},
jER:function jER(d){this.a=d},
jES:function jES(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
jET:function jET(d){this.a=d}}
B=c[0]
C=c[2]
D=c[455]
A=a.updateHolder(c[289],A)
var z=a.updateTypes([])
A.jER.prototype={
$1(d){var x,w=this.a
if(!w.a)x=d instanceof B.H&&A.uMa(d)
else x=!0
w.a=x},
$S:38}
A.jES.prototype={
$1(d){var x,w,v=this
if(!(d instanceof B.H))return
if(v.b)x=v.a.c||!v.c
else x=!1
w=A.u5u(d,x,v.d)
x=v.a
x.b=Math.max(x.b,w)
x.a=x.a+(d.a0(C.aV,1/0,d.gb3())-w)
x.c=!1},
$S:38}
A.jET.prototype={
$1(d){if(d instanceof D.vv)++this.a.a
return!0},
$S:307};(function inheritance(){var x=a.inheritMany
x(B.dn,[A.jER,A.jES,A.jET])})()
var y={h:B.Q("b6u"),d:B.Q("uS<@,@>")}};
(a=>{a["ks4yzVVG3Jr6MM0YQr/5js1/kEs="]=a.current})($__dart_deferred_initializers__);