((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={dOE:function dOE(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},dOF:function dOF(){},cr4:function cr4(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},dOC:function dOC(){},bHN:function bHN(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.a0j$=d
_.dP$=e
_.af$=f
_.a=null},dLe:function dLe(d,e,f,g,h,i,j){var _=this
_.dC=d
_.y1=e
_.y2=f
_.cF$=g
_.a4$=h
_.bn$=i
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
_.dx=$},bvt:function bvt(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
_.a=a0},dOB:function dOB(d,e,f){this.f=d
this.d=e
this.a=f}},D
B=c[0]
C=c[2]
A=a.updateHolder(c[142],A)
D=c[432]
A.dOE.prototype={
bQ7(d){var x=this.c
return d.ZY(this.d,x,x)},
S(d){var x=this
return"SliverGridGeometry("+C.d.ar(B.a(["scrollOffset: "+B.aN(x.a),"crossAxisOffset: "+B.aN(x.b),"mainAxisExtent: "+B.aN(x.c),"crossAxisExtent: "+B.aN(x.d)],y.x),", ")+")"}}
A.dOF.prototype={}
A.cr4.prototype={
b_r(d){var x=this.b
return x>1e-10?this.a*C.h.ib(d,x):0},
b_q(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.h.cg(d/x)-1)
return 0},
csD(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
af7(d){var x=this,w=x.a,v=C.r.a7(d,w)
return new A.dOE(C.r.ib(d,w)*x.b,x.csD(v*x.c),x.d,x.e)},
aRT(d){var x
if(d===0)return 0
x=this.b
return x*(C.r.ib(d-1,this.a)+1)-(x-this.d)}}
A.dOC.prototype={}
A.bHN.prototype={
S(d){return"crossAxisOffset="+B.aN(this.w)+"; "+this.bWB(0)}}
A.dLe.prototype={
eK(d){if(!(d.b instanceof A.bHN))d.b=new A.bHN(!1,null,null)},
sbR3(d){var x=this
if(x.dC===d)return
if(B.ba(d)!==B.ba(x.dC)||d.h2(x.dC))x.ae()
x.dC=d},
a_f(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bx(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.S.prototype.ga6.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.dC.a2w(a8)
t=u.b_r(w)
s=isFinite(v)?u.b_q(v):a7
if(a6.a4$!=null){r=a6.aRk(t)
a6.L4(r,s!=null?a6.aRl(s):0)}else a6.L4(0,0)
q=u.af7(t)
if(a6.a4$==null)if(!a6.aqD(t,q.a)){p=u.aRT(a9.gL2())
a6.dy=D.Bn(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.Lk()
return}o=q.a
n=o+q.c
m=a6.a4$
m.toString
m=m.b
m.toString
l=y.c
m=l.a(m).b
m.toString
k=m-1
m=y.t
j=a7
for(;k>=t;--k){i=u.af7(k)
h=i.c
g=a6.aVz(a8.ZY(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a4$
h.toString
h.lI(q.bQ7(a8))
j=a6.a4$
h=j.b
h.toString
m.a(h)
h.a=o
h.w=q.b}h=j.b
h.toString
h=l.a(h).b
h.toString
k=h+1
h=B.ar(a6).m("aB.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.af7(k)
e=i.c
a0=a8.ZY(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).af$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.aVy(a0,j)
if(g==null){d=!0
break}}else g.lI(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.bn$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.a05(a8,t,m,o,n)
a4=a6.KY(a8,Math.min(x,o),n)
a5=a6.OK(a8,o,n)
a6.dy=D.Bn(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.Lk()}}
A.bvt.prototype={
bEw(d){return new A.dOB(this.to,this.x1,null)}}
A.dOB.prototype={
aI(d){var x,w=null
y.v.a(d)
x=new B.av(w,y.F)
x.an(w,y.d)
x=new A.dLe(this.f,d,B.aw(y.e,y.g),0,w,w,x)
x.aH()
return x},
aU(d,e){e.sbR3(this.f)},
aTV(d,e,f,g,h){var x,w
this.bWC(d,e,f,g,h)
x=this.f.a2w(d)
w=this.d.guV()
w.toString
w=x.aRT(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.ab,[A.dOE,A.dOF,A.dOC])
w(A.cr4,A.dOF)
w(A.bHN,D.wi)
w(A.dLe,D.Qa)
w(A.bvt,D.c1l)
w(A.dOB,D.Jf)})()
B.cq(b.typeUniverse,JSON.parse('{"bHN":{"wi":[],"abr":[],"fp":["H"],"WP":[],"f2":[]},"dLe":{"Qa":[],"k5":[],"aB":["H","wi"],"S":[],"aU":[],"aB.1":"wi","aB.0":"H"},"bvt":{"i":[],"b":[]},"dOB":{"Jf":[],"aT":[],"b":[]}}'))
var y={d:B.M("cH"),x:B.M("p<k>"),F:B.M("av<cH>"),g:B.M("H"),z:B.M("v_"),t:B.M("bHN"),v:B.M("abs"),c:B.M("wi"),e:B.M("y")}};
(a=>{a["uVmsUshkhpG/mqWYhzFHG9t7sls="]=a.current})($__dart_deferred_initializers__);