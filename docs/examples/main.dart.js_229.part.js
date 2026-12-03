((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
x8(d,e,f,g,h,i){return new A.che(i,h,d,f,g,e,null)},
che:function che(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
NT:function NT(d,e,f){this.dv$=d
this.ae$=e
this.a=f},
aYk:function aYk(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.F=d
_.X=e
_.a6=f
_.ad=g
_.aj=h
_.aE=i
_.aD=null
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
i1g:function i1g(){},
i1F:function i1F(){},
i1h:function i1h(){},
i1i:function i1i(d){this.a=d},
i1w:function i1w(d){this.a=d},
i1n:function i1n(){},
i1o:function i1o(){},
i1p:function i1p(d,e){this.a=d
this.b=e},
du4:function du4(){},
du7:function du7(){}},D
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[268],A)
D=c[320]
A.che.prototype={
aJ(d){var x=this,w=new A.aYk(x.e,x.f,x.r,x.w,d.q(y.n).w,x.x,0,null,null,new B.ba(),B.aW())
w.aH()
return w},
aW(d,e){var x=this
y.r.a(e)
e.snX(x.e)
e.savx(x.f)
e.shT(x.r)
e.sX9(x.w)
e.aE=x.x
e.sbR(d.q(y.n).w)}}
A.NT.prototype={}
A.aYk.prototype={
snX(d){if(d===this.F)return
this.F=d
this.af()},
savx(d){if(d===this.X)return
this.X=d
this.af()},
shT(d){if(d===this.a6)return
this.a6=d
this.af()},
sX9(d){if(d===this.ad)return
this.ad=d
this.af()},
sbR(d){if(d===this.aj)return
this.aj=d
this.af()},
f0(d){if(!(d.b instanceof A.NT))d.b=new A.NT(null,null,C.N)},
gam0(){var x,w,v,u,t,s,r=this.io(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.K)(r),++v){t=r[v]
s=C.ap.dE(t.dy,1/0,t.gaG())
x+=s
w=Math.max(w,s)}q=this.ad?w*u:x
return q+this.F*Math.max(0,u-1)},
gaEp(){return C.e.b2(this.io(),0,new A.i1g())},
b5(d){return C.e.b2(this.io(),0,new A.i1F())},
aY(d){return this.gam0()},
aU(d){return this.aAG(d)},
aX(d){return this.aAG(d)},
aAG(d){var x,w,v=this,u=v.io()
if(u.length===0)return 0
if(v.gam0()<=d)return C.e.b2(u,0,new A.i1h())
x=C.e.b2(u,0,new A.i1i(isFinite(d)?d:v.gaEp()))
w=u.length
return x+v.X*Math.max(0,w-1)},
iH(d){return this.u8(d)},
cg(d){return this.aAH(d,!0)},
bF(){this.fy=this.aAH(y.a.a(B.M.prototype.ga5.call(this)),!1)},
aAH(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.io()
if(b1.length===0)return new B.z(B.ai(0,b2.a,b2.b),B.ai(0,b2.c,b2.d))
x=b2.b
w=a9.gam0()
v=w>x+1e-10
u=new A.i1w(b3)
t=a9.aj===C.J
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ad){q=b1.length
p=(r-a9.F*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.K)(b1),++m){l=b1[m]
if(n)k=B.dh(b0,p)
else{j=C.ap.dE(l.dy,1/0,l.gaG())
k=new B.E(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aI(new B.z(r,C.e.b2(q,0,new A.i1n())))
if(!b3){o=C.e.b2(q,0,new A.i1o())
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
a3=a3>=0?new B.B(o+a3,n.gL()):B.O(B.a6())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.t(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaEp()
a6=B.dh(b0,r)
for(q=B.aF(b1).k("d5<1>"),o=new B.d5(b1,q),o=new B.cV(o,o.gag(0),q.k("cV<cf.E>")),n=!b3,q=q.k("cf.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.t(0,a7)}a7+=a4.b+a9.X}i=b2.aI(new B.z(r,a7-a9.X))}if(!b3&&a9.aD!==v){q=a9.aD
a9.aD=v
a8=a9.aE
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.eb.ok$.push(new A.i1p(a8,v))}return i},
U(d,e){return this.hY(d,e)},
d5(d,e){return this.i6(d,e)}}
A.du4.prototype={
aR(d){var x,w,v
this.dR(d)
x=this.a3$
for(w=y.o;x!=null;){x.aR(d)
v=x.b
v.toString
x=w.a(v).ae$}},
az(){var x,w,v
this.dQ()
x=this.a3$
for(w=y.o;x!=null;){x.az()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.du7.prototype={}
var z=a.updateTypes(["q(q)"])
A.i1g.prototype={
$2(d,e){return Math.max(d,e.a8(C.ap,1/0,e.gaG()))},
$S:29}
A.i1F.prototype={
$2(d,e){return Math.max(d,e.a8(C.b_,1/0,e.gbe()))},
$S:29}
A.i1h.prototype={
$2(d,e){return Math.max(d,e.a8(C.b9,1/0,e.gbj()))},
$S:29}
A.i1i.prototype={
$2(d,e){return d+e.a8(C.b9,this.a,e.gbj())},
$S:29}
A.i1w.prototype={
$2(d,e){var x
if(this.a)x=d.a8(C.aI,e,d.gcr())
else{d.bB(e,!0)
x=d.gJ()}return x},
$S:45}
A.i1n.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:178}
A.i1o.prototype={
$2(d,e){return d+e.a},
$S:178}
A.i1p.prototype={
$1(d){return this.a.$1(this.b)},
$S:5};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.aYk.prototype,"gbe","b5",0)
x(w,"gaG","aY",0)
x(w,"gbs","aU",0)
x(w,"gbj","aX",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.che,B.ds)
v(A.NT,B.dI)
v(A.du4,B.D)
v(A.du7,A.du4)
v(A.aYk,A.du7)
u(B.dr,[A.i1g,A.i1F,A.i1h,A.i1i,A.i1w,A.i1n,A.i1o])
v(A.i1p,B.cT)
x(A.du4,B.as)
w(A.du7,B.bl)})()
B.cj(b.typeUniverse,JSON.parse('{"NT":{"dI":["D"],"dS":[],"eW":["D"],"eu":[]},"che":{"ds":[],"aZ":[],"b":[]},"aYk":{"bl":["D","NT"],"D":[],"as":["D","NT"],"M":[],"b1":[],"as.1":"NT","bl.1":"NT","bl.0":"D","as.0":"D"}}'))
var y={a:B.I("E"),n:B.I("dJ"),A:B.I("p<z>"),g:B.I("D"),o:B.I("NT"),r:B.I("aYk")}};
(a=>{a["xjsFLhgxCG76GxKUOADoSZPEYHw="]=a.current})($__dart_deferred_initializers__);