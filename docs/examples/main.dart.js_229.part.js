((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
x_(d,e,f,g,h,i){return new A.chG(i,h,d,f,g,e,null)},
chG:function chG(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
O0:function O0(d,e,f){this.dv$=d
this.ae$=e
this.a=f},
aYd:function aYd(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.G=d
_.X=e
_.a6=f
_.af=g
_.am=h
_.aG=i
_.aE=null
_.cl$=j
_.a2$=k
_.bu$=l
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
i5r:function i5r(){},
i5Q:function i5Q(){},
i5s:function i5s(){},
i5t:function i5t(d){this.a=d},
i5H:function i5H(d){this.a=d},
i5y:function i5y(){},
i5z:function i5z(){},
i5A:function i5A(d,e){this.a=d
this.b=e},
duN:function duN(){},
duQ:function duQ(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[324]
A=a.updateHolder(c[273],A)
A.chG.prototype={
aK(d){var x=this,w=new A.aYd(x.e,x.f,x.r,x.w,d.q(y.n).w,x.x,0,null,null,new B.bc(),B.aX())
w.aI()
return w},
aZ(d,e){var x=this
y.r.a(e)
e.snV(x.e)
e.saw1(x.f)
e.si2(x.r)
e.sXc(x.w)
e.aG=x.x
e.sbZ(d.q(y.n).w)}}
A.O0.prototype={}
A.aYd.prototype={
snV(d){if(d===this.G)return
this.G=d
this.ag()},
saw1(d){if(d===this.X)return
this.X=d
this.ag()},
si2(d){if(d===this.a6)return
this.a6=d
this.ag()},
sXc(d){if(d===this.af)return
this.af=d
this.ag()},
sbZ(d){if(d===this.am)return
this.am=d
this.ag()},
eU(d){if(!(d.b instanceof A.O0))d.b=new A.O0(null,null,C.M)},
gam7(){var x,w,v,u,t,s,r=this.i9(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.J)(r),++v){t=r[v]
s=C.am.dH(t.dy,1/0,t.gaH())
x+=s
w=Math.max(w,s)}q=this.af?w*u:x
return q+this.G*Math.max(0,u-1)},
gaER(){return C.e.b7(this.i9(),0,new A.i5r())},
b4(d){return C.e.b7(this.i9(),0,new A.i5Q())},
aY(d){return this.gam7()},
aX(d){return this.aB3(d)},
b0(d){return this.aB3(d)},
aB3(d){var x,w,v=this,u=v.i9()
if(u.length===0)return 0
if(v.gam7()<=d)return C.e.b7(u,0,new A.i5s())
x=C.e.b7(u,0,new A.i5t(isFinite(d)?d:v.gaER()))
w=u.length
return x+v.X*Math.max(0,w-1)},
ix(d){return this.un(d)},
cg(d){return this.aB4(d,!0)},
bG(){this.fy=this.aB4(y.a.a(B.M.prototype.ga4.call(this)),!1)},
aB4(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.i9()
if(b1.length===0)return new B.y(B.ai(0,b2.a,b2.b),B.ai(0,b2.c,b2.d))
x=b2.b
w=a9.gam7()
v=w>x+1e-10
u=new A.i5H(b3)
t=a9.am===C.H
s=!v
if(s){r=isFinite(x)?x:w
if(a9.af){q=b1.length
p=(r-a9.G*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.J)(b1),++m){l=b1[m]
if(n)k=B.dg(b0,p)
else{j=C.am.dH(l.dy,1/0,l.gaH())
k=new B.E(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aJ(new B.y(r,C.e.b7(q,0,new A.i5y())))
if(!b3){o=C.e.b7(q,0,new A.i5z())
k=b1.length
h=a9.G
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
for(o=D.af(b1,0,y.g),n=J.a_(o.a),o=o.b,k=new D.ad(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.B(o+a3,n.gM()):B.P(B.a7())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.r(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaER()
a6=B.dg(b0,r)
for(q=B.aJ(b1).k("d3<1>"),o=new B.d3(b1,q),o=new B.cU(o,o.gah(0),q.k("cU<cg.E>")),n=!b3,q=q.k("cg.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.r(0,a7)}a7+=a4.b+a9.X}i=b2.aJ(new B.y(r,a7-a9.X))}if(!b3&&a9.aE!==v){q=a9.aE
a9.aE=v
a8=a9.aG
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.eh.ok$.push(new A.i5A(a8,v))}return i},
T(d,e){return this.hR(d,e)},
d_(d,e){return this.hX(d,e)}}
A.duN.prototype={
aS(d){var x,w,v
this.dS(d)
x=this.a2$
for(w=y.o;x!=null;){x.aS(d)
v=x.b
v.toString
x=w.a(v).ae$}},
aw(){var x,w,v
this.dT()
x=this.a2$
for(w=y.o;x!=null;){x.aw()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.duQ.prototype={}
var z=a.updateTypes(["q(q)"])
A.i5r.prototype={
$2(d,e){return Math.max(d,e.a9(C.am,1/0,e.gaH()))},
$S:28}
A.i5Q.prototype={
$2(d,e){return Math.max(d,e.a9(C.b0,1/0,e.gbd()))},
$S:28}
A.i5s.prototype={
$2(d,e){return Math.max(d,e.a9(C.b7,1/0,e.gbj()))},
$S:28}
A.i5t.prototype={
$2(d,e){return d+e.a9(C.b7,this.a,e.gbj())},
$S:28}
A.i5H.prototype={
$2(d,e){var x
if(this.a)x=d.a9(C.aD,e,d.gcn())
else{d.bB(e,!0)
x=d.gJ()}return x},
$S:45}
A.i5y.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:181}
A.i5z.prototype={
$2(d,e){return d+e.a},
$S:181}
A.i5A.prototype={
$1(d){return this.a.$1(this.b)},
$S:5};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.aYd.prototype,"gbd","b4",0)
x(w,"gaH","aY",0)
x(w,"gbt","aX",0)
x(w,"gbj","b0",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.chG,B.dn)
v(A.O0,B.dH)
v(A.duN,B.D)
v(A.duQ,A.duN)
v(A.aYd,A.duQ)
u(B.dG,[A.i5r,A.i5Q,A.i5s,A.i5t,A.i5H,A.i5y,A.i5z])
v(A.i5A,B.cS)
x(A.duN,B.as)
w(A.duQ,B.bh)})()
B.ck(b.typeUniverse,JSON.parse('{"O0":{"dH":["D"],"dU":[],"eV":["D"],"et":[]},"chG":{"dn":[],"aZ":[],"b":[]},"aYd":{"bh":["D","O0"],"D":[],"as":["D","O0"],"M":[],"b1":[],"as.1":"O0","bh.1":"O0","bh.0":"D","as.0":"D"}}'))
var y={a:B.K("E"),n:B.K("dM"),A:B.K("p<y>"),g:B.K("D"),o:B.K("O0"),r:B.K("aYd")}};
(a=>{a["sYt/ssSmzP9vx5VDDyiOjG/MoiE="]=a.current})($__dart_deferred_initializers__);