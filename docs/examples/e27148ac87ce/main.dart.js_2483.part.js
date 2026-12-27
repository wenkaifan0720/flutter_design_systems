((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={eqF:function eqF(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},eqG:function eqG(){},cRd:function cRd(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},eqD:function eqD(){},c1w:function c1w(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.a3k$=d
_.dZ$=e
_.ak$=f
_.a=null},en9:function en9(d,e,f,g,h,i,j){var _=this
_.dd=d
_.y1=e
_.y2=f
_.cK$=g
_.a6$=h
_.bw$=i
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
_.dx=$},bO6:function bO6(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
_.a=a0},eqC:function eqC(d,e,f){this.f=d
this.d=e
this.a=f}},D
B=c[0]
C=c[2]
A=a.updateHolder(c[154],A)
D=c[453]
A.eqF.prototype={
c2k(d){var x=this.c
return d.a1P(this.d,x,x)},
W(d){var x=this
return"SliverGridGeometry("+C.d.ap(B.a(["scrollOffset: "+B.aR(x.a),"crossAxisOffset: "+B.aR(x.b),"mainAxisExtent: "+B.aR(x.c),"crossAxisExtent: "+B.aR(x.d)],y.x),", ")+")"}}
A.eqG.prototype={}
A.cRd.prototype={
b78(d){var x=this.b
return x>1e-10?this.a*C.i.ii(d,x):0},
b77(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.cq(d/x)-1)
return 0},
cMd(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
aj6(d){var x=this,w=x.a,v=C.w.a7(d,w)
return new A.eqF(C.w.ii(d,w)*x.b,x.cMd(v*x.c),x.d,x.e)},
aZw(d){var x
if(d===0)return 0
x=this.b
return x*(C.w.ii(d-1,this.a)+1)-(x-this.d)}}
A.eqD.prototype={}
A.c1w.prototype={
W(d){return"crossAxisOffset="+B.aR(this.w)+"; "+this.c98(0)}}
A.en9.prototype={
eL(d){if(!(d.b instanceof A.c1w))d.b=new A.c1w(!1,null,null)},
sc3k(d){var x=this
if(x.dd===d)return
if(B.br(d)!==B.br(x.dd)||d.h3(x.dd))x.ah()
x.dd=d},
a28(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bs(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.U.prototype.ga4.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.dd.a5y(a8)
t=u.b78(w)
s=isFinite(v)?u.b77(v):a7
if(a6.a6$!=null){r=a6.aYV(t)
a6.N4(r,s!=null?a6.aYW(s):0)}else a6.N4(0,0)
q=u.aj6(t)
if(a6.a6$==null)if(!a6.avL(t,q.a)){p=u.aZw(a9.gN3())
a6.dy=D.B5(a7,a7,!1,a7,a7,p,0,0,0,p,a7,a7)
a9.Nh()
return}o=q.a
n=o+q.c
m=a6.a6$
m.toString
m=m.b
m.toString
l=y.c
m=l.a(m).b
m.toString
k=m-1
m=y.t
j=a7
for(;k>=t;--k){i=u.aj6(k)
h=i.c
g=a6.b2e(a8.a1P(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a6$
h.toString
h.l2(q.c2k(a8))
j=a6.a6$
h=j.b
h.toString
m.a(h)
h.a=o
h.w=q.b}h=j.b
h.toString
h=l.a(h).b
h.toString
k=h+1
h=B.av(a6).n("aF.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.aj6(k)
e=i.c
a0=a8.a1P(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ak$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.b2d(a0,j)
if(g==null){d=!0
break}}else g.l2(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.bw$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.a35(a8,t,m,o,n)
a4=a6.MZ(a8,Math.min(x,o),n)
a5=a6.JW(a8,o,n)
a6.dy=D.B5(a5,a7,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7,a7)
if(a3===n)a9.R8=!0
a9.Nh()}}
A.bO6.prototype={
bRx(d){return new A.eqC(this.to,this.x1,null)}}
A.eqC.prototype={
aF(d){var x,w=null
y.v.a(d)
x=new B.as(w,y.F)
x.am(w,y.d)
x=new A.en9(this.f,d,B.ay(y.e,y.g),0,w,w,x)
x.aE()
return x},
aW(d,e){e.sc3k(this.f)},
b0C(d,e,f,g,h){var x,w
this.c99(d,e,f,g,h)
x=this.f.a5y(d)
w=this.d.gwa()
w.toString
w=x.aZw(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.ag,[A.eqF,A.eqG,A.eqD])
w(A.cRd,A.eqG)
w(A.c1w,D.yc)
w(A.en9,D.TX)
w(A.bO6,D.coc)
w(A.eqC,D.Mq)})()
B.cB(b.typeUniverse,JSON.parse('{"c1w":{"yc":[],"agG":[],"fS":["H"],"a_N":[],"fo":[]},"en9":{"TX":[],"jJ":[],"aF":["H","yc"],"U":[],"aX":[],"aF.1":"yc","aF.0":"H"},"bO6":{"i":[],"b":[]},"eqC":{"Mq":[],"aU":[],"b":[]}}'))
var y={d:B.Q("cv"),x:B.Q("o<j>"),F:B.Q("as<cv>"),g:B.Q("H"),z:B.Q("tE"),t:B.Q("c1w"),v:B.Q("agH"),c:B.Q("yc"),e:B.Q("w")}};
(a=>{a["oTiLrVOi0Dmc136F+UgGImjGiYA="]=a.current})($__dart_deferred_initializers__);