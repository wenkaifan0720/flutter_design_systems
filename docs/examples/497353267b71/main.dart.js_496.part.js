((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
jK(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s){var x,w,v=null
if(j==null)x=g!=null?new B.ai(g,v,v,v,v,v,v,C.X):v
else x=j
if(s!=null||m!=null){w=h==null?v:h.Ol(m,s)
if(w==null)w=B.dA(m,s)}else w=h
return new A.Pa(e,d,p,x,l,w,o,q,r,f,i,k,v,n)},
az2:function az2(d,e){this.a=d
this.b=e},
b_s:function b_s(d,e){this.a=d
this.b=e},
Pa:function Pa(d,e,f,g,h,i,j,k,l,m,n,o,p,q){var _=this
_.r=d
_.w=e
_.x=f
_.y=g
_.z=h
_.Q=i
_.as=j
_.at=k
_.ax=l
_.ay=m
_.c=n
_.d=o
_.e=p
_.a=q},
ewr:function ewr(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.c5$=d
_.ak$=e
_.c=_.a=null},
ktJ:function ktJ(){},
ktK:function ktK(){},
ktL:function ktL(){},
ktM:function ktM(){},
ktN:function ktN(){},
ktO:function ktO(){},
ktP:function ktP(){},
ktQ:function ktQ(){},
uM3(){var x=new Float64Array(4)
x[3]=1
return new A.afI(x)},
afI:function afI(d){this.a=d}},D,E
B=c[0]
C=c[2]
A=a.updateHolder(c[348],A)
D=c[357]
E=c[368]
A.az2.prototype={
ms(d){var x=B.Pn(this.a,this.b,d)
x.toString
return x}}
A.b_s.prototype={
ms(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.FT(new Float64Array(3)),a3=new B.FT(new Float64Array(3)),a4=A.uM3(),a5=A.uM3(),a6=new B.FT(new Float64Array(3)),a7=new B.FT(new Float64Array(3))
this.a.bU9(a2,a4,a6)
this.b.bU9(a3,a5,a7)
x=1-a8
w=a2.vL(x).aA(0,a3.vL(a8))
v=a4.vL(x).aA(0,a5.vL(a8))
u=new Float64Array(4)
t=new A.afI(u)
t.jo(v)
t.pR()
s=a6.vL(x).aA(0,a7.vL(a8))
x=new Float64Array(16)
v=new B.eS(x)
r=u[0]
q=u[1]
p=u[2]
o=u[3]
n=r+r
m=q+q
l=p+p
k=r*n
j=r*m
i=r*l
h=q*m
g=q*l
f=p*l
e=o*n
d=o*m
a0=o*l
a1=w.a
x[0]=1-(h+f)
x[1]=j+a0
x[2]=i-d
x[3]=0
x[4]=j-a0
x[5]=1-(k+f)
x[6]=g+e
x[7]=0
x[8]=i+d
x[9]=g-e
x[10]=1-(k+h)
x[11]=0
x[12]=a1[0]
x[13]=a1[1]
x[14]=a1[2]
x[15]=1
x=s.a
v.kq(x[0],x[1],x[2],1)
return v}}
A.Pa.prototype={
p(){return new A.ewr(null,null)}}
A.ewr.prototype={
qh(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.ktJ()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.ktK()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.ktL()))
v.db=w.a(d.$3(v.db,v.a.z,new A.ktM()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.ktN()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.ktO()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.ktP()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.ktQ()))},
h(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.glB(),l=o.CW
l=l==null?n:l.bE(m.gq())
x=o.cx
x=x==null?n:x.bE(m.gq())
w=o.cy
w=w==null?n:w.bE(m.gq())
v=o.db
v=v==null?n:v.bE(m.gq())
u=o.dx
u=u==null?n:u.bE(m.gq())
t=o.dy
t=t==null?n:t.bE(m.gq())
s=o.fr
s=s==null?n:s.bE(m.gq())
r=o.fx
r=r==null?n:r.bE(m.gq())
q=o.a
p=q.ay
return B.bo(l,q.r,p,n,u,w,v,n,n,t,x,s,r,n)}}
A.afI.prototype={
jo(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.dV(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
c3Y(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.dV(r)
r[3]=x*0.5
x=0.5/x
r[0]=(s[5]-s[7])*x
r[1]=(s[6]-s[2])*x
r[2]=(s[1]-s[3])*x}else{if(r<q)w=q<p?2:1
else w=r<p?2:0
v=(w+1)%3
u=(w+2)%3
r=w*3
q=v*3
p=u*3
x=Math.sqrt(s[r+w]-s[q+v]-s[p+u]+1)
t=this.a
t.$flags&2&&B.dV(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
pR(){var x,w,v,u=Math.sqrt(this.gagz())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.dV(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
gagz(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gad(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
vL(d){var x=new Float64Array(4),w=new A.afI(x)
w.jo(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
ba(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.ge0R(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.i.ba(g,a4)
x=C.i.ba(d,a1)
w=C.i.ba(e,a2)
v=C.i.ba(f,a3)
u=C.i.ba(g,a3)
t=C.i.ba(e,a1)
s=C.i.ba(f,a4)
r=C.i.ba(d,a2)
q=C.i.ba(g,a2)
p=C.i.ba(f,a1)
o=C.i.ba(d,a3)
n=C.i.ba(e,a4)
m=C.i.ba(g,a1)
l=C.i.ba(d,a4)
k=C.i.ba(e,a3)
j=C.i.ba(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.afI(i)},
j(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.afI){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
gaa(d){return B.dx(this.a)},
aA(d,e){var x,w=new Float64Array(4),v=new A.afI(w)
v.jo(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
bd(d,e){var x,w=new Float64Array(4),v=new A.afI(w)
v.jo(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
v(d,e){return this.a[e]},
a2(d,e,f){var x=this.a
x.$flags&2&&B.dV(x)
x[e]=f},
W(d){var x=this.a
return B.aR(x[0])+", "+B.aR(x[1])+", "+B.aR(x[2])+" @ "+B.aR(x[3])}}
var z=a.updateTypes(["KT(@)","VO(@)","az2(@)","b_s(@)"])
A.ktJ.prototype={
$1(d){return new D.KT(y.k.a(d),null)},
$S:z+0}
A.ktK.prototype={
$1(d){return new E.VO(y.m.a(d),null)},
$S:z+1}
A.ktL.prototype={
$1(d){return new B.PH(y.r.a(d),null)},
$S:505}
A.ktM.prototype={
$1(d){return new B.PH(y.r.a(d),null)},
$S:505}
A.ktN.prototype={
$1(d){return new A.az2(y.a.a(d),null)},
$S:z+2}
A.ktO.prototype={
$1(d){return new E.VO(y.m.a(d),null)},
$S:z+1}
A.ktP.prototype={
$1(d){return new A.b_s(y.E.a(d),null)},
$S:z+3}
A.ktQ.prototype={
$1(d){return new D.KT(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bs,[A.az2,A.b_s])
w(A.Pa,B.zl)
w(A.ewr,B.zM)
x(B.dn,[A.ktJ,A.ktK,A.ktL,A.ktM,A.ktN,A.ktO,A.ktP,A.ktQ])
w(A.afI,B.af)})()
B.cB(b.typeUniverse,JSON.parse('{"az2":{"bs":["A"],"c7":["A"],"bs.T":"A","c7.T":"A"},"b_s":{"bs":["eS"],"c7":["eS"],"bs.T":"eS","c7.T":"eS"},"Pa":{"k":[],"b":[]},"ewr":{"m":["Pa"]}}'))
var y=(function rtii(){var x=B.Q
return{k:x("p4"),a:x("A"),r:x("jC"),m:x("fw"),E:x("eS"),b:x("KT?"),e:x("az2?"),d:x("PH?"),f:x("VO?"),w:x("b_s?")}})()};
(a=>{a["tPAjyrKxwHl6BJZY9toAPXsgQ5k="]=a.current})($__dart_deferred_initializers__);