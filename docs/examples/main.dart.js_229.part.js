((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
x8(d,e,f,g,h,i){return new A.chn(i,h,d,f,g,e,null)},
chn:function chn(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
NZ:function NZ(d,e,f){this.dv$=d
this.ae$=e
this.a=f},
aYn:function aYn(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.F=d
_.X=e
_.a5=f
_.ad=g
_.aj=h
_.aE=i
_.aC=null
_.co$=j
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
i2D:function i2D(){},
i31:function i31(){},
i2E:function i2E(){},
i2F:function i2F(d){this.a=d},
i2T:function i2T(d){this.a=d},
i2K:function i2K(){},
i2L:function i2L(){},
i2M:function i2M(d,e){this.a=d
this.b=e},
dup:function dup(){},
dus:function dus(){}},D
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[269],A)
D=c[321]
A.chn.prototype={
aI(d){var x=this,w=new A.aYn(x.e,x.f,x.r,x.w,d.q(y.n).w,x.x,0,null,null,new B.bc(),B.aW())
w.aH()
return w},
aX(d,e){var x=this
y.r.a(e)
e.snV(x.e)
e.savz(x.f)
e.shS(x.r)
e.sXa(x.w)
e.aE=x.x
e.sbS(d.q(y.n).w)}}
A.NZ.prototype={}
A.aYn.prototype={
snV(d){if(d===this.F)return
this.F=d
this.af()},
savz(d){if(d===this.X)return
this.X=d
this.af()},
shS(d){if(d===this.a5)return
this.a5=d
this.af()},
sXa(d){if(d===this.ad)return
this.ad=d
this.af()},
sbS(d){if(d===this.aj)return
this.aj=d
this.af()},
f0(d){if(!(d.b instanceof A.NZ))d.b=new A.NZ(null,null,C.N)},
gam3(){var x,w,v,u,t,s,r=this.io(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.K)(r),++v){t=r[v]
s=C.ap.dE(t.dy,1/0,t.gaG())
x+=s
w=Math.max(w,s)}q=this.ad?w*u:x
return q+this.F*Math.max(0,u-1)},
gaEt(){return C.e.b2(this.io(),0,new A.i2D())},
b5(d){return C.e.b2(this.io(),0,new A.i31())},
b_(d){return this.gam3()},
aU(d){return this.aAJ(d)},
aZ(d){return this.aAJ(d)},
aAJ(d){var x,w,v=this,u=v.io()
if(u.length===0)return 0
if(v.gam3()<=d)return C.e.b2(u,0,new A.i2E())
x=C.e.b2(u,0,new A.i2F(isFinite(d)?d:v.gaEt()))
w=u.length
return x+v.X*Math.max(0,w-1)},
iG(d){return this.u9(d)},
ci(d){return this.aAK(d,!0)},
bG(){this.fy=this.aAK(y.a.a(B.M.prototype.ga6.call(this)),!1)},
aAK(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.io()
if(b1.length===0)return new B.A(B.ai(0,b2.a,b2.b),B.ai(0,b2.c,b2.d))
x=b2.b
w=a9.gam3()
v=w>x+1e-10
u=new A.i2T(b3)
t=a9.aj===C.I
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ad){q=b1.length
p=(r-a9.F*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.K)(b1),++m){l=b1[m]
if(n)k=B.dh(b0,p)
else{j=C.ap.dE(l.dy,1/0,l.gaG())
k=new B.E(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aJ(new B.A(r,C.e.b2(q,0,new A.i2K())))
if(!b3){o=C.e.b2(q,0,new A.i2L())
k=b1.length
h=a9.F
g=k-1
f=i.a
e=Math.max(0,f-(o+h*Math.max(0,g)))
if(n)d=new B.B(0,h)
else{switch(a9.a5.a){case 0:o=new B.B(0,h)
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
a3=a3>=0?new B.B(o+a3,n.gL()):B.O(B.a7())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.t(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaEt()
a6=B.dh(b0,r)
for(q=B.aG(b1).k("d5<1>"),o=new B.d5(b1,q),o=new B.cW(o,o.gag(0),q.k("cW<cg.E>")),n=!b3,q=q.k("cg.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.t(0,a7)}a7+=a4.b+a9.X}i=b2.aJ(new B.A(r,a7-a9.X))}if(!b3&&a9.aC!==v){q=a9.aC
a9.aC=v
a8=a9.aE
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.ec.ok$.push(new A.i2M(a8,v))}return i},
U(d,e){return this.hX(d,e)},
da(d,e){return this.i5(d,e)}}
A.dup.prototype={
aR(d){var x,w,v
this.dR(d)
x=this.a3$
for(w=y.o;x!=null;){x.aR(d)
v=x.b
v.toString
x=w.a(v).ae$}},
az(){var x,w,v
this.dP()
x=this.a3$
for(w=y.o;x!=null;){x.az()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.dus.prototype={}
var z=a.updateTypes(["q(q)"])
A.i2D.prototype={
$2(d,e){return Math.max(d,e.a8(C.ap,1/0,e.gaG()))},
$S:29}
A.i31.prototype={
$2(d,e){return Math.max(d,e.a8(C.b_,1/0,e.gbe()))},
$S:29}
A.i2E.prototype={
$2(d,e){return Math.max(d,e.a8(C.b9,1/0,e.gbj()))},
$S:29}
A.i2F.prototype={
$2(d,e){return d+e.a8(C.b9,this.a,e.gbj())},
$S:29}
A.i2T.prototype={
$2(d,e){var x
if(this.a)x=d.a8(C.aJ,e,d.gcv())
else{d.bB(e,!0)
x=d.gJ()}return x},
$S:45}
A.i2K.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:168}
A.i2L.prototype={
$2(d,e){return d+e.a},
$S:168}
A.i2M.prototype={
$1(d){return this.a.$1(this.b)},
$S:5};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.aYn.prototype,"gbe","b5",0)
x(w,"gaG","b_",0)
x(w,"gbs","aU",0)
x(w,"gbj","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.chn,B.dr)
v(A.NZ,B.dI)
v(A.dup,B.D)
v(A.dus,A.dup)
v(A.aYn,A.dus)
u(B.dq,[A.i2D,A.i31,A.i2E,A.i2F,A.i2T,A.i2K,A.i2L])
v(A.i2M,B.cU)
x(A.dup,B.as)
w(A.dus,B.bl)})()
B.cl(b.typeUniverse,JSON.parse('{"NZ":{"dI":["D"],"dR":[],"eX":["D"],"ev":[]},"chn":{"dr":[],"aZ":[],"b":[]},"aYn":{"bl":["D","NZ"],"D":[],"as":["D","NZ"],"M":[],"b1":[],"as.1":"NZ","bl.1":"NZ","bl.0":"D","as.0":"D"}}'))
var y={a:B.I("E"),n:B.I("dJ"),A:B.I("p<A>"),g:B.I("D"),o:B.I("NZ"),r:B.I("aYn")}};
(a=>{a["5M+PPGTWLz6PKQ6yseC/s0J9bsc="]=a.current})($__dart_deferred_initializers__);