((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
x0(d,e,f,g,h,i){return new A.chU(i,h,d,f,g,e,null)},
chU:function chU(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
O_:function O_(d,e,f){this.dv$=d
this.ae$=e
this.a=f},
aYh:function aYh(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.G=d
_.X=e
_.a6=f
_.af=g
_.am=h
_.aF=i
_.aE=null
_.ck$=j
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
i5p:function i5p(){},
i5O:function i5O(){},
i5q:function i5q(){},
i5r:function i5r(d){this.a=d},
i5F:function i5F(d){this.a=d},
i5w:function i5w(){},
i5x:function i5x(){},
i5y:function i5y(d,e){this.a=d
this.b=e},
dvE:function dvE(){},
dvH:function dvH(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[320]
A=a.updateHolder(c[269],A)
A.chU.prototype={
aK(d){var x=this,w=new A.aYh(x.e,x.f,x.r,x.w,d.q(y.n).w,x.x,0,null,null,new B.bb(),B.aW())
w.aI()
return w},
aZ(d,e){var x=this
y.r.a(e)
e.snR(x.e)
e.savi(x.f)
e.si1(x.r)
e.sWZ(x.w)
e.aF=x.x
e.sbM(d.q(y.n).w)}}
A.O_.prototype={}
A.aYh.prototype={
snR(d){if(d===this.G)return
this.G=d
this.ag()},
savi(d){if(d===this.X)return
this.X=d
this.ag()},
si1(d){if(d===this.a6)return
this.a6=d
this.ag()},
sWZ(d){if(d===this.af)return
this.af=d
this.ag()},
sbM(d){if(d===this.am)return
this.am=d
this.ag()},
eR(d){if(!(d.b instanceof A.O_))d.b=new A.O_(null,null,C.N)},
galN(){var x,w,v,u,t,s,r=this.i8(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.J)(r),++v){t=r[v]
s=C.ap.dI(t.dy,1/0,t.gaH())
x+=s
w=Math.max(w,s)}q=this.af?w*u:x
return q+this.G*Math.max(0,u-1)},
gaEa(){return C.e.b6(this.i8(),0,new A.i5p())},
b4(d){return C.e.b6(this.i8(),0,new A.i5O())},
aY(d){return this.galN()},
aX(d){return this.aAn(d)},
b0(d){return this.aAn(d)},
aAn(d){var x,w,v=this,u=v.i8()
if(u.length===0)return 0
if(v.galN()<=d)return C.e.b6(u,0,new A.i5q())
x=C.e.b6(u,0,new A.i5r(isFinite(d)?d:v.gaEa()))
w=u.length
return x+v.X*Math.max(0,w-1)},
iw(d){return this.ug(d)},
cg(d){return this.aAo(d,!0)},
bG(){this.fy=this.aAo(y.a.a(B.M.prototype.ga4.call(this)),!1)},
aAo(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.i8()
if(b1.length===0)return new B.y(B.ag(0,b2.a,b2.b),B.ag(0,b2.c,b2.d))
x=b2.b
w=a9.galN()
v=w>x+1e-10
u=new A.i5F(b3)
t=a9.am===C.I
s=!v
if(s){r=isFinite(x)?x:w
if(a9.af){q=b1.length
p=(r-a9.G*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.J)(b1),++m){l=b1[m]
if(n)k=B.dk(b0,p)
else{j=C.ap.dI(l.dy,1/0,l.gaH())
k=new B.E(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aJ(new B.y(r,C.e.b6(q,0,new A.i5w())))
if(!b3){o=C.e.b6(q,0,new A.i5x())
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
for(o=D.af(b1,0,y.g),n=J.a1(o.a),o=o.b,k=new D.ad(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.B(o+a3,n.gM()):B.Q(B.a7())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.r(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaEa()
a6=B.dk(b0,r)
for(q=B.aH(b1).k("d7<1>"),o=new B.d7(b1,q),o=new B.cY(o,o.gah(0),q.k("cY<ci.E>")),n=!b3,q=q.k("ci.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.r(0,a7)}a7+=a4.b+a9.X}i=b2.aJ(new B.y(r,a7-a9.X))}if(!b3&&a9.aE!==v){q=a9.aE
a9.aE=v
a8=a9.aF
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.eh.ok$.push(new A.i5y(a8,v))}return i},
T(d,e){return this.hR(d,e)},
d0(d,e){return this.hX(d,e)}}
A.dvE.prototype={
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
A.dvH.prototype={}
var z=a.updateTypes(["q(q)"])
A.i5p.prototype={
$2(d,e){return Math.max(d,e.a9(C.ap,1/0,e.gaH()))},
$S:29}
A.i5O.prototype={
$2(d,e){return Math.max(d,e.a9(C.b3,1/0,e.gbc()))},
$S:29}
A.i5q.prototype={
$2(d,e){return Math.max(d,e.a9(C.ba,1/0,e.gbi()))},
$S:29}
A.i5r.prototype={
$2(d,e){return d+e.a9(C.ba,this.a,e.gbi())},
$S:29}
A.i5F.prototype={
$2(d,e){var x
if(this.a)x=d.a9(C.aG,e,d.gcl())
else{d.bB(e,!0)
x=d.gJ()}return x},
$S:46}
A.i5w.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:175}
A.i5x.prototype={
$2(d,e){return d+e.a},
$S:175}
A.i5y.prototype={
$1(d){return this.a.$1(this.b)},
$S:5};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.aYh.prototype,"gbc","b4",0)
x(w,"gaH","aY",0)
x(w,"gbr","aX",0)
x(w,"gbi","b0",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.chU,B.dr)
v(A.O_,B.dG)
v(A.dvE,B.D)
v(A.dvH,A.dvE)
v(A.aYh,A.dvH)
u(B.dF,[A.i5p,A.i5O,A.i5q,A.i5r,A.i5F,A.i5w,A.i5x])
v(A.i5y,B.cW)
x(A.dvE,B.as)
w(A.dvH,B.bh)})()
B.cm(b.typeUniverse,JSON.parse('{"O_":{"dG":["D"],"dU":[],"eV":["D"],"eu":[]},"chU":{"dr":[],"aZ":[],"b":[]},"aYh":{"bh":["D","O_"],"D":[],"as":["D","O_"],"M":[],"b1":[],"as.1":"O_","bh.1":"O_","bh.0":"D","as.0":"D"}}'))
var y={a:B.K("E"),n:B.K("dN"),A:B.K("p<y>"),g:B.K("D"),o:B.K("O_"),r:B.K("aYh")}};
(a=>{a["bJE5ZhJz6+I7DvfAXS+zFF2clPI="]=a.current})($__dart_deferred_initializers__);