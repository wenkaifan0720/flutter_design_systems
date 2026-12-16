((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={d_O:function d_O(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},d_P:function d_P(){},bQc:function bQc(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},bQb:function bQb(){},beD:function beD(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.SQ$=d
_.dH$=e
_.ae$=f
_.a=null},cXw:function cXw(d,e,f,g,h,i,j){var _=this
_.da=d
_.y1=e
_.y2=f
_.cB$=g
_.a3$=h
_.bA$=i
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
nyj(d,e,f,g,h,i){var x=null,w=d==null
w=w?F.hu:x
return new A.bEW(f,new G.TX(g,h,!0,!0,!0,0,D.bsr(),x),i,C.x,!1,d,x,w,x,!1,x,0,x,x,h,F.I7,e,x,x,C.m,C.aH,x)},
bEW:function bEW(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
d_N:function d_N(d,e,f){this.f=d
this.d=e
this.a=f}},E,D,F,G
B=c[0]
C=c[2]
A=a.updateHolder(c[112],A)
E=c[1366]
D=c[359]
F=c[381]
G=c[350]
A.d_O.prototype={
blw(d){var x=this.c
return d.RF(this.d,x,x)},
N(d){var x=this
return"SliverGridGeometry("+C.d.aC(B.a(["scrollOffset: "+B.aC(x.a),"crossAxisOffset: "+B.aC(x.b),"mainAxisExtent: "+B.aC(x.c),"crossAxisExtent: "+B.aC(x.d)],y.x),", ")+")"}}
A.d_P.prototype={}
A.bQc.prototype={
aGK(d){var x=this.b
return x>1e-10?this.a*C.i.iG(d,x):0},
aGJ(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.ca(d/x)-1)
return 0},
bQK(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
a3n(d){var x=this,w=x.a,v=C.q.a5(d,w)
return new A.d_O(C.q.iG(d,w)*x.b,x.bQK(v*x.c),x.d,x.e)},
az4(d){var x
if(d===0)return 0
x=this.b
return x*(C.q.iG(d-1,this.a)+1)-(x-this.d)}}
A.bQb.prototype={}
A.beD.prototype={
N(d){return"crossAxisOffset="+B.aC(this.w)+"; "+this.br5(0)}}
A.cXw.prototype={
eR(d){if(!(d.b instanceof A.beD))d.b=new A.beD(!1,null,null)},
sbml(d){var x=this
if(x.da===d)return
if(B.b_(d)!==B.b_(x.da)||d.hg(x.da))x.ag()
x.da=d},
RV(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bB(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.P.prototype.ga6.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.da.UA(a8)
t=u.aGK(w)
s=isFinite(v)?u.aGJ(v):a7
if(a6.a3$!=null){r=a6.ayB(t)
a6.Fo(r,s!=null?a6.ayC(s):0)}else a6.Fo(0,0)
q=u.a3n(t)
if(a6.a3$==null)if(!a6.ac7(t,q.a)){p=u.az4(a9.gFn())
a6.dy=D.x8(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.FC()
return}o=q.a
n=o+q.c
m=a6.a3$
m.toString
m=m.b
m.toString
l=y.c
m=l.a(m).b
m.toString
k=m-1
m=y.t
j=a7
for(;k>=t;--k){i=u.a3n(k)
h=i.c
g=a6.aCr(a8.RF(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a3$
h.toString
h.lG(q.blw(a8))
j=a6.a3$
h=j.b
h.toString
m.a(h)
h.a=o
h.w=q.b}h=j.b
h.toString
h=l.a(h).b
h.toString
k=h+1
h=B.ai(a6).l("ay.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.a3n(k)
e=i.c
a0=a8.RF(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ae$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.aCq(a0,j)
if(g==null){d=!0
break}}else g.lG(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.bA$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.SG(a8,t,m,o,n)
a4=a6.Fj(a8,Math.min(x,o),n)
a5=a6.In(a8,o,n)
a6.dy=D.x8(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.FC()}}
A.bEW.prototype={
bbx(d){return new A.d_N(this.to,this.x1,null)}}
A.d_N.prototype={
aK(d){var x=new A.cXw(this.f,y.v.a(d),B.az(y.e,y.g),0,null,null,B.aT())
x.aJ()
return x},
b_(d,e){e.sbml(this.f)},
aAX(d,e,f,g,h){var x,w
this.br6(d,e,f,g,h)
x=this.f.UA(d)
w=this.d.gqr()
w.toString
w=x.az4(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.d_O,A.d_P,A.bQb])
w(A.bQc,A.d_P)
w(A.beD,D.tp)
w(A.cXw,D.J0)
w(A.bEW,D.bur)
w(A.d_N,D.DC)})()
B.cy(b.typeUniverse,JSON.parse('{"beD":{"tp":[],"a_G":[],"fc":["I"],"Oi":[],"eU":[]},"cXw":{"J0":[],"iO":[],"ay":["I","tp"],"P":[],"aY":[],"ay.1":"tp","ay.0":"I"},"bEW":{"i":[],"b":[]},"d_N":{"DC":[],"aV":[],"b":[]}}'))
var y={x:B.L("o<l>"),g:B.L("I"),z:B.L("qG"),t:B.L("beD"),v:B.L("a_H"),c:B.L("tp"),e:B.L("x")};(function constants(){E.avL=new B.kL(0.4,0,1,1)
E.a6I=new B.af(16,0,4,0)
E.axz=new B.K(20,0,20,3)
E.aQV=new B.cj([C.iD,C.RH,C.jJ,C.RG],B.L("cj<h_,cu>"))
E.O1=new B.V(5,"scrolledUnder")})()};
(a=>{a["eBWCSviHt16kaDXgE+6z0Qvy36k="]=a.current})($__dart_deferred_initializers__);