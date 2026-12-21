((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
yb(d,e,f,g,h,i){return new A.bcN(i,h,d,f,g,e,null)},
bcN:function bcN(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
Wo:function Wo(d,e,f){this.du$=d
this.ad$=e
this.a=f},
bqb:function bqb(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.L=d
_.Y=e
_.U=f
_.ah=g
_.am=h
_.aC=i
_.aJ=null
_.cs$=j
_.a_$=k
_.bb$=l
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
kiq:function kiq(){},
kiP:function kiP(){},
kir:function kir(){},
kis:function kis(d){this.a=d},
kiG:function kiG(d){this.a=d},
kix:function kix(){},
kiy:function kiy(){},
kiz:function kiz(d,e){this.a=d
this.b=e},
ewp:function ewp(){},
ews:function ews(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[354]
A=a.updateHolder(c[258],A)
A.bcN.prototype={
aL(d){var x=this,w=new A.bqb(x.e,x.f,x.r,x.w,d.q(y.n).w,x.x,0,null,null,new B.bg(),B.aU())
w.aK()
return w},
aZ(d,e){var x=this
y.r.a(e)
e.sou(x.e)
e.saG8(x.f)
e.siT(x.r)
e.sGA(x.w)
e.aC=x.x
e.sbW(d.q(y.n).w)}}
A.Wo.prototype={}
A.bqb.prototype={
sou(d){if(d===this.L)return
this.L=d
this.af()},
saG8(d){if(d===this.Y)return
this.Y=d
this.af()},
siT(d){if(d===this.U)return
this.U=d
this.af()},
sGA(d){if(d===this.ah)return
this.ah=d
this.af()},
sbW(d){if(d===this.am)return
this.am=d
this.af()},
eu(d){if(!(d.b instanceof A.Wo))d.b=new A.Wo(null,null,C.K)},
gav_(){var x,w,v,u,t,s,r=this.hc(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.F)(r),++v){t=r[v]
s=C.au.dW(t.dy,1/0,t.gaA())
x+=s
w=Math.max(w,s)}q=this.ah?w*u:x
return q+this.L*Math.max(0,u-1)},
gaPX(){return C.d.aO(this.hc(),0,new A.kiq())},
b_(d){return C.d.aO(this.hc(),0,new A.kiP())},
aS(d){return this.gav_()},
aQ(d){return this.aLI(d)},
aW(d){return this.aLI(d)},
aLI(d){var x,w,v=this,u=v.hc()
if(u.length===0)return 0
if(v.gav_()<=d)return C.d.aO(u,0,new A.kir())
x=C.d.aO(u,0,new A.kis(isFinite(d)?d:v.gaPX()))
w=u.length
return x+v.Y*Math.max(0,w-1)},
hV(d){return this.v2(d)},
c8(d){return this.aLJ(d,!0)},
by(){this.fy=this.aLJ(y.a.a(B.P.prototype.ga6.call(this)),!1)},
aLJ(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.hc()
if(b1.length===0)return new B.D(B.ab(0,b2.a,b2.b),B.ab(0,b2.c,b2.d))
x=b2.b
w=a9.gav_()
v=w>x+1e-10
u=new A.kiG(b3)
t=a9.am===C.E
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ah){q=b1.length
p=(r-a9.L*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.F)(b1),++m){l=b1[m]
if(n)k=B.dp(b0,p)
else{j=C.au.dW(l.dy,1/0,l.gaA())
k=new B.B(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aE(new B.D(r,C.d.aO(q,0,new A.kix())))
if(!b3){o=C.d.aO(q,0,new A.kiy())
k=b1.length
h=a9.L
g=k-1
f=i.a
e=Math.max(0,f-(o+h*Math.max(0,g)))
if(n)d=new B.v(0,h)
else{switch(a9.U.a){case 0:o=new B.v(0,h)
break
case 1:o=new B.v(e,h)
break
case 2:o=new B.v(e/2,h)
break
case 3:o=k>1?new B.v(0,h+e/g):new B.v(0,h)
break
case 4:o=e/k
o=new B.v(o/2,h+o)
break
case 5:o=e/(k+1)
o=new B.v(o,h+o)
break
default:o=b0}d=o}a0=d.a
a1=d.b
for(o=D.a0(b1,0,y.g),n=J.Q(o.a),o=o.b,k=new D.a1(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.v(o+a3,n.gG()):B.N(B.a_())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.p(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaPX()
a6=B.dp(b0,r)
for(q=B.aN(b1).l("du<1>"),o=new B.du(b1,q),o=new B.dk(o,o.gag(0),q.l("dk<cw.E>")),n=!b3,q=q.l("cw.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.p(0,a7)}a7+=a4.b+a9.Y}i=b2.aE(new B.D(r,a7-a9.Y))}if(!b3&&a9.aJ!==v){q=a9.aJ
a9.aJ=v
a8=a9.aC
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.ev.U$.push(new A.kiz(a8,v))}return i},
J(d,e){return this.hB(d,e)},
cP(d,e){return this.hO(d,e)}}
A.ewp.prototype={
aV(d){var x,w,v
this.dM(d)
x=this.a_$
for(w=y.o;x!=null;){x.aV(d)
v=x.b
v.toString
x=w.a(v).ad$}},
az(){var x,w,v
this.dN()
x=this.a_$
for(w=y.o;x!=null;){x.az()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.ews.prototype={}
var z=a.updateTypes(["t(t)"])
A.kiq.prototype={
$2(d,e){return Math.max(d,e.a0(C.au,1/0,e.gaA()))},
$S:28}
A.kiP.prototype={
$2(d,e){return Math.max(d,e.a0(C.aT,1/0,e.gb1()))},
$S:28}
A.kir.prototype={
$2(d,e){return Math.max(d,e.a0(C.ba,1/0,e.gb9()))},
$S:28}
A.kis.prototype={
$2(d,e){return d+e.a0(C.ba,this.a,e.gb9())},
$S:28}
A.kiG.prototype={
$2(d,e){var x
if(this.a)x=d.a0(C.aE,e,d.gc4())
else{d.bk(e,!0)
x=d.gM()}return x},
$S:44}
A.kix.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:189}
A.kiy.prototype={
$2(d,e){return d+e.a},
$S:189}
A.kiz.prototype={
$1(d){return this.a.$1(this.b)},
$S:6};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.bqb.prototype,"gb1","b_",0)
x(w,"gaA","aS",0)
x(w,"gbd","aQ",0)
x(w,"gb9","aW",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bcN,B.dn)
v(A.Wo,B.dJ)
v(A.ewp,B.I)
v(A.ews,A.ewp)
v(A.bqb,A.ews)
u(B.dX,[A.kiq,A.kiP,A.kir,A.kis,A.kiG,A.kix,A.kiy])
v(A.kiz,B.dc)
x(A.ewp,B.ax)
w(A.ews,B.bk)})()
B.cF(b.typeUniverse,JSON.parse('{"bcN":{"dn":[],"aV":[],"b":[]},"Wo":{"dJ":["I"],"e6":[],"f6":["I"],"eO":[]},"bqb":{"bk":["I","Wo"],"I":[],"ax":["I","Wo"],"P":[],"aY":[],"ax.1":"Wo","bk.1":"Wo","bk.0":"I","ax.0":"I"}}'))
var y={a:B.L("B"),n:B.L("e8"),A:B.L("o<D>"),g:B.L("I"),o:B.L("Wo"),r:B.L("bqb")}};
(a=>{a["U+VIbHGfqIPFfDnDzYsBkS7E280="]=a.current})($__dart_deferred_initializers__);