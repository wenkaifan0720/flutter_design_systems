((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={c2L:function c2L(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},c2M:function c2M(){},b6K:function b6K(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},b6J:function b6J(){},aFm:function aFm(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.Mi$=d
_.dr$=e
_.a7$=f
_.a=null},c_A:function c_A(d,e,f,g,h,i,j){var _=this
_.eK=d
_.y1=e
_.y2=f
_.c4$=g
_.Y$=h
_.bo$=i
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
jHb(d,e,f,g,h,i){var x=null,w=d==null
w=w?F.fP:x
return new A.aYU(f,new G.HW(g,h,!0,!0,!0,0,D.aPC(),x),i,C.w,!1,d,x,w,x,!1,x,0,x,x,h,F.By,e,x,x,C.n,C.au,x)},
aYU:function aYU(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
c2K:function c2K(d,e,f){this.f=d
this.d=e
this.a=f}},E,G,D,F
B=c[0]
C=c[2]
A=a.updateHolder(c[95],A)
E=c[1020]
G=c[287]
D=c[296]
F=c[309]
A.c2L.prototype={
b0w(d){var x=this.c
return d.Ls(this.d,x,x)},
D(d){var x=this
return"SliverGridGeometry("+C.e.aL(B.a(["scrollOffset: "+B.at(x.a),"crossAxisOffset: "+B.at(x.b),"mainAxisExtent: "+B.at(x.c),"crossAxisExtent: "+B.at(x.d)],y.x),", ")+")"}}
A.c2M.prototype={}
A.b6K.prototype={
asF(d){var x=this.b
return x>1e-10?this.a*C.i.jk(d,x):0},
asE(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.fe(d/x)-1)
return 0},
bq7(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
Wn(d){var x=this,w=x.a,v=C.p.a5(d,w)
return new A.c2L(C.p.jk(d,w)*x.b,x.bq7(v*x.c),x.d,x.e)},
am5(d){var x
if(d===0)return 0
x=this.b
return x*(C.p.jk(d-1,this.a)+1)-(x-this.d)}}
A.b6J.prototype={}
A.aFm.prototype={
D(d){return"crossAxisOffset="+B.at(this.w)+"; "+this.b5Y(0)}}
A.c_A.prototype={
eB(d){if(!(d.b instanceof A.aFm))d.b=new A.aFm(!1,null,null)},
sb1h(d){var x=this
if(x.eK===d)return
if(B.aM(d)!==B.aM(x.eK)||d.ju(x.eK))x.a8()
x.eK=d},
LC(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bv(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.J.prototype.gZ.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.eK.NR(a8)
t=u.asF(w)
s=isFinite(v)?u.asE(v):a7
if(a6.Y$!=null){r=a6.alF(t)
a6.AL(r,s!=null?a6.alG(s):0)}else a6.AL(0,0)
q=u.Wn(t)
if(a6.Y$==null)if(!a6.a2D(t,q.a)){p=u.am5(a9.gAI())
a6.dy=D.pY(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.AU()
return}o=q.a
n=o+q.c
m=a6.Y$
m.toString
m=m.b
m.toString
l=y.c
m=l.a(m).b
m.toString
k=m-1
m=y.t
j=a7
for(;k>=t;--k){i=u.Wn(k)
h=i.c
g=a6.aoX(a8.Ls(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.Y$
h.toString
h.kh(q.b0w(a8))
j=a6.Y$
h=j.b
h.toString
m.a(h)
h.a=o
h.w=q.b}h=j.b
h.toString
h=l.a(h).b
h.toString
k=h+1
h=B.a4(a6).k("aq.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.Wn(k)
e=i.c
a0=a8.Ls(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).a7$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.aoW(a0,j)
if(g==null){d=!0
break}}else g.kh(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.bo$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.Me(a8,t,m,o,n)
a4=a6.AD(a8,Math.min(x,o),n)
a5=a6.Dl(a8,o,n)
a6.dy=D.pY(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.AU()}}
A.aYU.prototype={
aSu(d){return new A.c2K(this.to,this.x1,null)}}
A.c2K.prototype={
aB(d){var x=new A.c_A(this.f,y.v.a(d),B.av(y.e,y.g),0,null,null,B.aT())
x.aA()
return x},
aM(d,e){e.sb1h(this.f)},
anI(d,e,f,g,h){var x,w
this.b5Z(d,e,f,g,h)
x=this.f.NR(d)
w=this.d.gnv()
w.toString
w=x.am5(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a0,[A.c2L,A.c2M,A.b6J])
w(A.b6K,A.c2M)
w(A.aFm,D.nH)
w(A.c_A,D.zV)
w(A.aYU,D.aQS)
w(A.c2K,D.vL)})()
B.bP(b.typeUniverse,JSON.parse('{"aFm":{"nH":[],"MW":[],"eK":["z"],"DM":[],"el":[]},"c_A":{"zV":[],"h8":[],"aq":["z","nH"],"J":[],"aW":[],"aq.1":"nH","aq.0":"z"},"aYU":{"j":[],"b":[]},"c2K":{"vL":[],"aV":[],"b":[]}}'))
var y={x:B.G("p<n>"),g:B.G("z"),z:B.G("qC"),t:B.G("aFm"),v:B.G("MY"),c:B.G("nH"),e:B.G("v")};(function constants(){E.adY=new B.jA(0.4,0,1,1)
E.axn=new B.cy([C.fB,C.IT,C.h2,C.IS],B.G("cy<fa,bG>"))
E.dF9=new B.K(0,40)
E.G_=new B.Q(5,"scrolledUnder")})()};
(a=>{a["fOCn9n4sJDPcryWGiaiHUml4GO4="]=a.current})($__dart_deferred_initializers__);