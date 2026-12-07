((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
wX(d,e,f,g,h,i){return new A.cgl(i,h,d,f,g,e,null)},
cgl:function cgl(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
NI:function NI(d,e,f){this.dv$=d
this.ae$=e
this.a=f},
aXM:function aXM(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.F=d
_.X=e
_.a6=f
_.ad=g
_.ak=h
_.aF=i
_.aD=null
_.cl$=j
_.a3$=k
_.bA$=l
_.dy=m
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=n
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
i09:function i09(){},
i0y:function i0y(){},
i0a:function i0a(){},
i0b:function i0b(d){this.a=d},
i0p:function i0p(d){this.a=d},
i0g:function i0g(){},
i0h:function i0h(){},
i0i:function i0i(d,e){this.a=d
this.b=e},
dt5:function dt5(){},
dt8:function dt8(){}},D
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[263],A)
D=c[313]
A.cgl.prototype={
aJ(d){var x=this,w=new A.aXM(x.e,x.f,x.r,x.w,d.q(y.n).w,x.x,0,null,null,new B.bb(),B.aX())
w.aI()
return w},
b_(d,e){var x=this
y.r.a(e)
e.snT(x.e)
e.sauI(x.f)
e.si6(x.r)
e.sWO(x.w)
e.aF=x.x
e.sbU(d.q(y.n).w)}}
A.NI.prototype={}
A.aXM.prototype={
snT(d){if(d===this.F)return
this.F=d
this.af()},
sauI(d){if(d===this.X)return
this.X=d
this.af()},
si6(d){if(d===this.a6)return
this.a6=d
this.af()},
sWO(d){if(d===this.ad)return
this.ad=d
this.af()},
sbU(d){if(d===this.ak)return
this.ak=d
this.af()},
f_(d){if(!(d.b instanceof A.NI))d.b=new A.NI(null,null,C.O)},
galo(){var x,w,v,u,t,s,r=this.ij(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.K)(r),++v){t=r[v]
s=C.aq.dD(t.dy,1/0,t.gaG())
x+=s
w=Math.max(w,s)}q=this.ad?w*u:x
return q+this.F*Math.max(0,u-1)},
gaDA(){return C.e.b2(this.ij(),0,new A.i09())},
b7(d){return C.e.b2(this.ij(),0,new A.i0y())},
b1(d){return this.galo()},
aV(d){return this.azP(d)},
b0(d){return this.azP(d)},
azP(d){var x,w,v=this,u=v.ij()
if(u.length===0)return 0
if(v.galo()<=d)return C.e.b2(u,0,new A.i0a())
x=C.e.b2(u,0,new A.i0b(isFinite(d)?d:v.gaDA()))
w=u.length
return x+v.X*Math.max(0,w-1)},
iE(d){return this.u5(d)},
ci(d){return this.azQ(d,!0)},
bG(){this.fy=this.azQ(y.a.a(B.M.prototype.ga5.call(this)),!1)},
azQ(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.ij()
if(b1.length===0)return new B.A(B.aj(0,b2.a,b2.b),B.aj(0,b2.c,b2.d))
x=b2.b
w=a9.galo()
v=w>x+1e-10
u=new A.i0p(b3)
t=a9.ak===C.I
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ad){q=b1.length
p=(r-a9.F*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.K)(b1),++m){l=b1[m]
if(n)k=B.dj(b0,p)
else{j=C.aq.dD(l.dy,1/0,l.gaG())
k=new B.E(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aH(new B.A(r,C.e.b2(q,0,new A.i0g())))
if(!b3){o=C.e.b2(q,0,new A.i0h())
k=b1.length
h=a9.F
g=k-1
f=i.a
e=Math.max(0,f-(o+h*Math.max(0,g)))
if(n)d=new B.B(0,h)
else{switch(a9.a6.a){case 0:o=new B.B(0,h)
break
case 1:o=new B.B(e,h)
break
case 2:o=new B.B(e/2,h)
break
case 3:o=k>1?new B.B(0,h+e/g):new B.B(0,h)
break
case 4:o=e/k
o=new B.B(o/2,h+o)
break
case 5:o=e/(k+1)
o=new B.B(o,h+o)
break
default:o=b0}d=o}a0=d.a
a1=d.b
for(o=D.ad(b1,0,y.g),n=J.a0(o.a),o=o.b,k=new D.ac(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.B(o+a3,n.gM()):B.Q(B.a7())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.t(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaDA()
a6=B.dj(b0,r)
for(q=B.aJ(b1).k("d7<1>"),o=new B.d7(b1,q),o=new B.cY(o,o.gag(0),q.k("cY<cj.E>")),n=!b3,q=q.k("cj.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.t(0,a7)}a7+=a4.b+a9.X}i=b2.aH(new B.A(r,a7-a9.X))}if(!b3&&a9.aD!==v){q=a9.aD
a9.aD=v
a8=a9.aF
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.ek.ok$.push(new A.i0i(a8,v))}return i},
U(d,e){return this.hU(d,e)},
d9(d,e){return this.i1(d,e)}}
A.dt5.prototype={
aR(d){var x,w,v
this.dO(d)
x=this.a3$
for(w=y.o;x!=null;){x.aR(d)
v=x.b
v.toString
x=w.a(v).ae$}},
aw(){var x,w,v
this.dP()
x=this.a3$
for(w=y.o;x!=null;){x.aw()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.dt8.prototype={}
var z=a.updateTypes(["q(q)"])
A.i09.prototype={
$2(d,e){return Math.max(d,e.a8(C.aq,1/0,e.gaG()))},
$S:29}
A.i0y.prototype={
$2(d,e){return Math.max(d,e.a8(C.b0,1/0,e.gbf()))},
$S:29}
A.i0a.prototype={
$2(d,e){return Math.max(d,e.a8(C.ba,1/0,e.gbk()))},
$S:29}
A.i0b.prototype={
$2(d,e){return d+e.a8(C.ba,this.a,e.gbk())},
$S:29}
A.i0p.prototype={
$2(d,e){var x
if(this.a)x=d.a8(C.aK,e,d.gct())
else{d.bB(e,!0)
x=d.gL()}return x},
$S:45}
A.i0g.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:175}
A.i0h.prototype={
$2(d,e){return d+e.a},
$S:175}
A.i0i.prototype={
$1(d){return this.a.$1(this.b)},
$S:5};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.aXM.prototype,"gbf","b7",0)
x(w,"gaG","b1",0)
x(w,"gbs","aV",0)
x(w,"gbk","b0",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.cgl,B.dq)
v(A.NI,B.dJ)
v(A.dt5,B.D)
v(A.dt8,A.dt5)
v(A.aXM,A.dt8)
u(B.dx,[A.i09,A.i0y,A.i0a,A.i0b,A.i0p,A.i0g,A.i0h])
v(A.i0i,B.cV)
x(A.dt5,B.as)
w(A.dt8,B.bk)})()
B.cr(b.typeUniverse,JSON.parse('{"NI":{"dJ":["D"],"dT":[],"eU":["D"],"ev":[]},"cgl":{"dq":[],"aZ":[],"b":[]},"aXM":{"bk":["D","NI"],"D":[],"as":["D","NI"],"M":[],"b1":[],"as.1":"NI","bk.1":"NI","bk.0":"D","as.0":"D"}}'))
var y={a:B.I("E"),n:B.I("dM"),A:B.I("p<A>"),g:B.I("D"),o:B.I("NI"),r:B.I("aXM")}};
(a=>{a["7OasHCnRD0HMSIkaZdJNktfAo0s="]=a.current})($__dart_deferred_initializers__);