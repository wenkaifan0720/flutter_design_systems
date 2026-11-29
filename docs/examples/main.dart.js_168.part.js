((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
tz(d,e,f,g,h,i){return new A.bZp(i,h,d,f,g,e,null)},
bZp:function bZp(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
Iu:function Iu(d,e,f){this.dr$=d
this.a7$=e
this.a=f},
aLG:function aLG(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.E=d
_.U=e
_.a4=f
_.ae=g
_.ak=h
_.aJ=i
_.aF=null
_.c4$=j
_.Y$=k
_.bo$=l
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
hjN:function hjN(){},
hkb:function hkb(){},
hjO:function hjO(){},
hjP:function hjP(d){this.a=d},
hk2:function hk2(d){this.a=d},
hjU:function hjU(){},
hjV:function hjV(){},
hjW:function hjW(d,e){this.a=d
this.b=e},
d4T:function d4T(){},
d4W:function d4W(){}},D
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[244],A)
D=c[296]
A.bZp.prototype={
aB(d){var x=this,w=new A.aLG(x.e,x.f,x.r,x.w,d.u(y.n).w,x.x,0,null,null,new B.b3(),B.aT())
w.aA()
return w},
aM(d,e){var x=this
y.r.a(e)
e.soU(x.e)
e.saql(x.f)
e.skr(x.r)
e.sTT(x.w)
e.aJ=x.x
e.sbK(d.u(y.n).w)}}
A.Iu.prototype={}
A.aLG.prototype={
soU(d){if(d===this.E)return
this.E=d
this.a8()},
saql(d){if(d===this.U)return
this.U=d
this.a8()},
skr(d){if(d===this.a4)return
this.a4=d
this.a8()},
sTT(d){if(d===this.ae)return
this.ae=d
this.a8()},
sbK(d){if(d===this.ak)return
this.ak=d
this.a8()},
eB(d){if(!(d.b instanceof A.Iu))d.b=new A.Iu(null,null,C.M)},
gahu(){var x,w,v,u,t,s,r=this.hE(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.F)(r),++v){t=r[v]
s=C.al.df(t.dy,1/0,t.gaw())
x+=s
w=Math.max(w,s)}q=this.ae?w*u:x
return q+this.E*Math.max(0,u-1)},
gayK(){return C.e.b_(this.hE(),0,new A.hjN())},
aV(d){return C.e.b_(this.hE(),0,new A.hkb())},
aK(d){return this.gahu()},
aI(d){return this.avj(d)},
aN(d){return this.avj(d)},
avj(d){var x,w,v=this,u=v.hE()
if(u.length===0)return 0
if(v.gahu()<=d)return C.e.b_(u,0,new A.hjO())
x=C.e.b_(u,0,new A.hjP(isFinite(d)?d:v.gayK()))
w=u.length
return x+v.U*Math.max(0,w-1)},
i_(d){return this.tC(d)},
bY(d){return this.avk(d,!0)},
bv(){this.fy=this.avk(y.a.a(B.J.prototype.gZ.call(this)),!1)},
avk(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.hE()
if(b1.length===0)return new B.K(B.al(0,b2.a,b2.b),B.al(0,b2.c,b2.d))
x=b2.b
w=a9.gahu()
v=w>x+1e-10
u=new A.hk2(b3)
t=a9.ak===C.E
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ae){q=b1.length
p=(r-a9.E*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.F)(b1),++m){l=b1[m]
if(n)k=B.dL(b0,p)
else{j=C.al.df(l.dy,1/0,l.gaw())
k=new B.A(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aR(new B.K(r,C.e.b_(q,0,new A.hjU())))
if(!b3){o=C.e.b_(q,0,new A.hjV())
k=b1.length
h=a9.E
g=k-1
f=i.a
e=Math.max(0,f-(o+h*Math.max(0,g)))
if(n)d=new B.w(0,h)
else{switch(a9.a4.a){case 0:o=new B.w(0,h)
break
case 1:o=new B.w(e,h)
break
case 2:o=new B.w(e/2,h)
break
case 3:o=k>1?new B.w(0,h+e/g):new B.w(0,h)
break
case 4:o=e/k
o=new B.w(o/2,h+o)
break
case 5:o=e/(k+1)
o=new B.w(o,h+o)
break
default:o=b0}d=o}a0=d.a
a1=d.b
for(o=D.ak(b1,0,y.g),n=J.Z(o.a),o=o.b,k=new D.aj(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.w(o+a3,n.gK()):B.O(B.a7())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.t(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gayK()
a6=B.dL(b0,r)
for(q=B.aE(b1).k("cO<1>"),o=new B.cO(b1,q),o=new B.cB(o,o.gab(0),q.k("cB<bS.E>")),n=!b3,q=q.k("bS.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.t(0,a7)}a7+=a4.b+a9.U}i=b2.aR(new B.K(r,a7-a9.U))}if(!b3&&a9.aF!==v){q=a9.aF
a9.aF=v
a8=a9.aJ
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.e3.ok$.push(new A.hjW(a8,v))}return i},
M(d,e){return this.hm(d,e)},
cO(d,e){return this.hA(d,e)}}
A.d4T.prototype={
aE(d){var x,w,v
this.dF(d)
x=this.Y$
for(w=y.o;x!=null;){x.aE(d)
v=x.b
v.toString
x=w.a(v).a7$}},
an(){var x,w,v
this.dA()
x=this.Y$
for(w=y.o;x!=null;){x.an()
v=x.b
v.toString
x=w.a(v).a7$}}}
A.d4W.prototype={}
var z=a.updateTypes(["q(q)"])
A.hjN.prototype={
$2(d,e){return Math.max(d,e.a0(C.al,1/0,e.gaw()))},
$S:28}
A.hkb.prototype={
$2(d,e){return Math.max(d,e.a0(C.aY,1/0,e.gb5()))},
$S:28}
A.hjO.prototype={
$2(d,e){return Math.max(d,e.a0(C.b4,1/0,e.gbc()))},
$S:28}
A.hjP.prototype={
$2(d,e){return d+e.a0(C.b4,this.a,e.gbc())},
$S:28}
A.hk2.prototype={
$2(d,e){var x
if(this.a)x=d.a0(C.aB,e,d.gc9())
else{d.bn(e,!0)
x=d.gF()}return x},
$S:43}
A.hjU.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:177}
A.hjV.prototype={
$2(d,e){return d+e.a},
$S:177}
A.hjW.prototype={
$1(d){return this.a.$1(this.b)},
$S:4};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.aLG.prototype,"gb5","aV",0)
x(w,"gaw","aK",0)
x(w,"gbg","aI",0)
x(w,"gbc","aN",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bZp,B.dc)
v(A.Iu,B.dx)
v(A.d4T,B.z)
v(A.d4W,A.d4T)
v(A.aLG,A.d4W)
u(B.d8,[A.hjN,A.hkb,A.hjO,A.hjP,A.hk2,A.hjU,A.hjV])
v(A.hjW,B.ck)
x(A.d4T,B.aq)
w(A.d4W,B.bb)})()
B.bP(b.typeUniverse,JSON.parse('{"Iu":{"dx":["z"],"dM":[],"eK":["z"],"el":[]},"bZp":{"dc":[],"aV":[],"b":[]},"aLG":{"bb":["z","Iu"],"z":[],"aq":["z","Iu"],"J":[],"aW":[],"aq.1":"Iu","bb.1":"Iu","bb.0":"z","aq.0":"z"}}'))
var y={a:B.G("A"),n:B.G("dn"),A:B.G("p<K>"),g:B.G("z"),o:B.G("Iu"),r:B.G("aLG")}};
(a=>{a["yeXTFwhW4ix5kX76UvoLseTIzVk="]=a.current})($__dart_deferred_initializers__);