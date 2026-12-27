((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={ep7:function ep7(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},ep8:function ep8(){},cQl:function cQl(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},ep5:function ep5(){},c0O:function c0O(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.a3c$=d
_.dY$=e
_.aj$=f
_.a=null},elC:function elC(d,e,f,g,h,i,j){var _=this
_.dd=d
_.y1=e
_.y2=f
_.cI$=g
_.a6$=h
_.bx$=i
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
_.dx=$},bNp:function bNp(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
_.a=a0},ep4:function ep4(d,e,f){this.f=d
this.d=e
this.a=f}},D
B=c[0]
C=c[2]
A=a.updateHolder(c[155],A)
D=c[455]
A.ep7.prototype={
c1J(d){var x=this.c
return d.a1G(this.d,x,x)},
W(d){var x=this
return"SliverGridGeometry("+C.d.ao(B.a(["scrollOffset: "+B.aR(x.a),"crossAxisOffset: "+B.aR(x.b),"mainAxisExtent: "+B.aR(x.c),"crossAxisExtent: "+B.aR(x.d)],y.x),", ")+")"}}
A.ep8.prototype={}
A.cQl.prototype={
b6V(d){var x=this.b
return x>1e-10?this.a*C.i.ig(d,x):0},
b6U(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.cp(d/x)-1)
return 0},
cLj(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
aiX(d){var x=this,w=x.a,v=C.w.a7(d,w)
return new A.ep7(C.w.ig(d,w)*x.b,x.cLj(v*x.c),x.d,x.e)},
aZi(d){var x
if(d===0)return 0
x=this.b
return x*(C.w.ig(d-1,this.a)+1)-(x-this.d)}}
A.ep5.prototype={}
A.c0O.prototype={
W(d){return"crossAxisOffset="+B.aR(this.w)+"; "+this.c8x(0)}}
A.elC.prototype={
eK(d){if(!(d.b instanceof A.c0O))d.b=new A.c0O(!1,null,null)},
sc2J(d){var x=this
if(x.dd===d)return
if(B.bq(d)!==B.bq(x.dd)||d.h1(x.dd))x.ah()
x.dd=d},
a20(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bs(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.U.prototype.ga4.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.dd.a5q(a8)
t=u.b6V(w)
s=isFinite(v)?u.b6U(v):a7
if(a6.a6$!=null){r=a6.aYI(t)
a6.MV(r,s!=null?a6.aYJ(s):0)}else a6.MV(0,0)
q=u.aiX(t)
if(a6.a6$==null)if(!a6.avA(t,q.a)){p=u.aZi(a9.gMU())
a6.dy=D.B_(a7,a7,!1,a7,a7,p,0,0,0,p,a7,a7)
a9.N9()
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
for(;k>=t;--k){i=u.aiX(k)
h=i.c
g=a6.b21(a8.a1G(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a6$
h.toString
h.l0(q.c1J(a8))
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
break}i=u.aiX(k)
e=i.c
a0=a8.a1G(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).aj$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.b20(a0,j)
if(g==null){d=!0
break}}else g.l0(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.bx$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.a2Y(a8,t,m,o,n)
a4=a6.MP(a8,Math.min(x,o),n)
a5=a6.JS(a8,o,n)
a6.dy=D.B_(a5,a7,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7,a7)
if(a3===n)a9.R8=!0
a9.N9()}}
A.bNp.prototype={
bQV(d){return new A.ep4(this.to,this.x1,null)}}
A.ep4.prototype={
aF(d){var x,w=null
y.v.a(d)
x=new B.au(w,y.F)
x.am(w,y.d)
x=new A.elC(this.f,d,B.ax(y.e,y.g),0,w,w,x)
x.aD()
return x},
aX(d,e){e.sc2J(this.f)},
b0o(d,e,f,g,h){var x,w
this.c8y(d,e,f,g,h)
x=this.f.a5q(d)
w=this.d.gw7()
w.toString
w=x.aZi(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.af,[A.ep7,A.ep8,A.ep5])
w(A.cQl,A.ep8)
w(A.c0O,D.xV)
w(A.elC,D.TQ)
w(A.bNp,D.cnm)
w(A.ep4,D.Mn)})()
B.cB(b.typeUniverse,JSON.parse('{"c0O":{"xV":[],"agw":[],"fO":["H"],"a_E":[],"fn":[]},"elC":{"TQ":[],"jH":[],"aF":["H","xV"],"U":[],"aX":[],"aF.1":"xV","aF.0":"H"},"bNp":{"i":[],"b":[]},"ep4":{"Mn":[],"aU":[],"b":[]}}'))
var y={d:B.Q("cv"),x:B.Q("o<j>"),F:B.Q("au<cv>"),g:B.Q("H"),z:B.Q("ty"),t:B.Q("c0O"),v:B.Q("agx"),c:B.Q("xV"),e:B.Q("w")}};
(a=>{a["oXVe7xomwKtM0SQoi52eqEhsH6c="]=a.current})($__dart_deferred_initializers__);