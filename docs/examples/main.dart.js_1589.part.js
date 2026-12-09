((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,F,A={cmC:function cmC(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},cmD:function cmD(){},bmy:function bmy(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},bmx:function bmx(){},aRQ:function aRQ(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.OV$=d
_.dv$=e
_.ae$=f
_.a=null},cju:function cju(d,e,f,g,h,i,j){var _=this
_.cR=d
_.y1=e
_.y2=f
_.cm$=g
_.a2$=h
_.bv$=i
_.b=_.dy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=j
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
kPn(d,e,f,g,h,i){var x=null,w=d==null
w=w?F.h7:x
return new A.bdt(f,new G.NC(g,h,!0,!0,!0,0,D.b2d(),x),i,C.w,!1,d,x,w,x,!1,x,0,x,x,h,F.DA,e,x,x,C.p,C.aA,x)},
bdt:function bdt(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
_.to=d
_.x1=e
_.dx=f
_.c=g
_.d=h
_.e=i
_.f=j
_.r=k
_.w=l
_.x=m
_.y=n
_.z=o
_.Q=p
_.as=q
_.at=r
_.ax=s
_.ay=t
_.ch=u
_.CW=v
_.cx=w
_.cy=x
_.a=a0},
cmB:function cmB(d,e,f){this.f=d
this.d=e
this.a=f}},E,G
B=c[0]
C=c[2]
D=c[325]
F=c[339]
A=a.updateHolder(c[104],A)
E=c[1162]
G=c[315]
A.cmC.prototype={
b8t(d){var x=this.c
return d.NY(this.d,x,x)},
I(d){var x=this
return"SliverGridGeometry("+C.e.aW(B.a(["scrollOffset: "+B.ay(x.a),"crossAxisOffset: "+B.ay(x.b),"mainAxisExtent: "+B.ay(x.c),"crossAxisExtent: "+B.ay(x.d)],y.x),", ")+")"}}
A.cmD.prototype={}
A.bmy.prototype={
ayC(d){var x=this.b
return x>1e-10?this.a*C.i.jO(d,x):0},
ayB(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.f3(d/x)-1)
return 0},
bA7(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
ZQ(d){var x=this,w=x.a,v=C.q.ad(d,w)
return new A.cmC(C.q.jO(d,w)*x.b,x.bA7(v*x.c),x.d,x.e)},
arp(d){var x
if(d===0)return 0
x=this.b
return x*(C.q.jO(d-1,this.a)+1)-(x-this.d)}}
A.bmx.prototype={}
A.aRQ.prototype={
I(d){return"crossAxisOffset="+B.ay(this.w)+"; "+this.bdC(0)}}
A.cju.prototype={
eV(d){if(!(d.b instanceof A.aRQ))d.b=new A.aRQ(!1,null,null)},
sb9d(d){var x=this
if(x.cR===d)return
if(B.aS(d)!==B.aS(x.cR)||d.jU(x.cR))x.ag()
x.cR=d},
O7(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bH(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.M.prototype.ga4.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.cR.Qs(a8)
t=u.ayC(w)
s=isFinite(v)?u.ayB(v):a7
if(a6.a2$!=null){r=a6.aqW(t)
a6.CL(r,s!=null?a6.aqX(s):0)}else a6.CL(0,0)
q=u.ZQ(t)
if(a6.a2$==null)if(!a6.a6F(t,q.a)){p=u.arp(a9.gCK())
a6.dy=D.tS(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.CY()
return}o=q.a
n=o+q.c
m=a6.a2$
m.toString
m=m.b
m.toString
l=y.c
m=l.a(m).b
m.toString
k=m-1
m=y.t
j=a7
for(;k>=t;--k){i=u.ZQ(k)
h=i.c
g=a6.auI(a8.NY(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a2$
h.toString
h.lo(q.b8t(a8))
j=a6.a2$
h=j.b
h.toString
m.a(h)
h.a=o
h.w=q.b}h=j.b
h.toString
h=l.a(h).b
h.toString
k=h+1
h=B.a9(a6).k("as.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.ZQ(k)
e=i.c
a0=a8.NY(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ae$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.auH(a0,j)
if(g==null){d=!0
break}}else g.lo(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.bv$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.OM(a8,t,m,o,n)
a4=a6.CG(a8,Math.min(x,o),n)
a5=a6.Fu(a8,o,n)
a6.dy=D.tS(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.CY()}}
A.bdt.prototype={
b_i(d){return new A.cmB(this.to,this.x1,null)}}
A.cmB.prototype={
aJ(d){var x=new A.cju(this.f,y.v.a(d),B.ar(y.e,y.g),0,null,null,B.aX())
x.aI()
return x},
b_(d,e){e.sb9d(this.f)},
atk(d,e,f,g,h){var x,w
this.bdD(d,e,f,g,h)
x=this.f.Qs(d)
w=this.d.goI()
w.toString
w=x.arp(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a0,[A.cmC,A.cmD,A.bmx])
w(A.bmy,A.cmD)
w(A.aRQ,D.pS)
w(A.cju,D.Eo)
w(A.bdt,D.b3X)
w(A.cmB,D.zC)})()
B.ck(b.typeUniverse,JSON.parse('{"aRQ":{"pS":[],"TM":[],"eW":["D"],"IG":[],"et":[]},"cju":{"Eo":[],"hy":[],"as":["D","pS"],"M":[],"b0":[],"as.1":"pS","as.0":"D"},"bdt":{"j":[],"b":[]},"cmB":{"zC":[],"aZ":[],"b":[]}}'))
var y={x:B.K("p<n>"),g:B.K("D"),z:B.K("or"),t:B.K("aRQ"),v:B.K("TO"),c:B.K("pS"),e:B.K("x")};(function constants(){E.an_=new B.jk(0.4,0,1,1)
E.aoE=new B.L(20,0,20,3)
E.aH2=new B.cw([C.h3,C.M7,C.hH,C.M6],B.K("cw<fr,bY>"))
E.IK=new B.S(5,"scrolledUnder")})()};
(a=>{a["e+C+Spet0Qw0bLLKAojsPylo2h4="]=a.current})($__dart_deferred_initializers__);