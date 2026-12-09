((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
x7(d,e,f,g,h,i){return new A.cik(i,h,d,f,g,e,null)},
cik:function cik(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
Of:function Of(d,e,f){this.dv$=d
this.ae$=e
this.a=f},
aYG:function aYG(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.G=d
_.X=e
_.a6=f
_.af=g
_.am=h
_.aG=i
_.aE=null
_.cm$=j
_.a2$=k
_.bv$=l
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
i8z:function i8z(){},
i8Y:function i8Y(){},
i8A:function i8A(){},
i8B:function i8B(d){this.a=d},
i8P:function i8P(d){this.a=d},
i8G:function i8G(){},
i8H:function i8H(){},
i8I:function i8I(d,e){this.a=d
this.b=e},
dvG:function dvG(){},
dvJ:function dvJ(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[325]
A=a.updateHolder(c[274],A)
A.cik.prototype={
aJ(d){var x=this,w=new A.aYG(x.e,x.f,x.r,x.w,d.q(y.n).w,x.x,0,null,null,new B.bc(),B.aX())
w.aI()
return w},
b_(d,e){var x=this
y.r.a(e)
e.snY(x.e)
e.saw9(x.f)
e.si2(x.r)
e.sXf(x.w)
e.aG=x.x
e.sbZ(d.q(y.n).w)}}
A.Of.prototype={}
A.aYG.prototype={
snY(d){if(d===this.G)return
this.G=d
this.ag()},
saw9(d){if(d===this.X)return
this.X=d
this.ag()},
si2(d){if(d===this.a6)return
this.a6=d
this.ag()},
sXf(d){if(d===this.af)return
this.af=d
this.ag()},
sbZ(d){if(d===this.am)return
this.am=d
this.ag()},
eV(d){if(!(d.b instanceof A.Of))d.b=new A.Of(null,null,C.M)},
gamf(){var x,w,v,u,t,s,r=this.i9(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.J)(r),++v){t=r[v]
s=C.am.dH(t.dy,1/0,t.gaH())
x+=s
w=Math.max(w,s)}q=this.af?w*u:x
return q+this.G*Math.max(0,u-1)},
gaEZ(){return C.e.b7(this.i9(),0,new A.i8z())},
b4(d){return C.e.b7(this.i9(),0,new A.i8Y())},
aZ(d){return this.gamf()},
aY(d){return this.aBc(d)},
b1(d){return this.aBc(d)},
aBc(d){var x,w,v=this,u=v.i9()
if(u.length===0)return 0
if(v.gamf()<=d)return C.e.b7(u,0,new A.i8A())
x=C.e.b7(u,0,new A.i8B(isFinite(d)?d:v.gaEZ()))
w=u.length
return x+v.X*Math.max(0,w-1)},
ix(d){return this.uq(d)},
cg(d){return this.aBd(d,!0)},
bH(){this.fy=this.aBd(y.a.a(B.M.prototype.ga4.call(this)),!1)},
aBd(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.i9()
if(b1.length===0)return new B.y(B.ai(0,b2.a,b2.b),B.ai(0,b2.c,b2.d))
x=b2.b
w=a9.gamf()
v=w>x+1e-10
u=new A.i8P(b3)
t=a9.am===C.I
s=!v
if(s){r=isFinite(x)?x:w
if(a9.af){q=b1.length
p=(r-a9.G*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.J)(b1),++m){l=b1[m]
if(n)k=B.dh(b0,p)
else{j=C.am.dH(l.dy,1/0,l.gaH())
k=new B.E(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aK(new B.y(r,C.e.b7(q,0,new A.i8G())))
if(!b3){o=C.e.b7(q,0,new A.i8H())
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
a3=a3>=0?new B.B(o+a3,n.gN()):B.P(B.a7())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.r(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaEZ()
a6=B.dh(b0,r)
for(q=B.aI(b1).k("d3<1>"),o=new B.d3(b1,q),o=new B.cU(o,o.gah(0),q.k("cU<cg.E>")),n=!b3,q=q.k("cg.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.r(0,a7)}a7+=a4.b+a9.X}i=b2.aK(new B.y(r,a7-a9.X))}if(!b3&&a9.aE!==v){q=a9.aE
a9.aE=v
a8=a9.aG
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.ei.ok$.push(new A.i8I(a8,v))}return i},
T(d,e){return this.hR(d,e)},
d_(d,e){return this.hX(d,e)}}
A.dvG.prototype={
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
A.dvJ.prototype={}
var z=a.updateTypes(["q(q)"])
A.i8z.prototype={
$2(d,e){return Math.max(d,e.a9(C.am,1/0,e.gaH()))},
$S:30}
A.i8Y.prototype={
$2(d,e){return Math.max(d,e.a9(C.b1,1/0,e.gbd()))},
$S:30}
A.i8A.prototype={
$2(d,e){return Math.max(d,e.a9(C.b8,1/0,e.gbk()))},
$S:30}
A.i8B.prototype={
$2(d,e){return d+e.a9(C.b8,this.a,e.gbk())},
$S:30}
A.i8P.prototype={
$2(d,e){var x
if(this.a)x=d.a9(C.aD,e,d.gcn())
else{d.bB(e,!0)
x=d.gJ()}return x},
$S:44}
A.i8G.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:177}
A.i8H.prototype={
$2(d,e){return d+e.a},
$S:177}
A.i8I.prototype={
$1(d){return this.a.$1(this.b)},
$S:5};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.aYG.prototype,"gbd","b4",0)
x(w,"gaH","aZ",0)
x(w,"gbt","aY",0)
x(w,"gbk","b1",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.cik,B.dp)
v(A.Of,B.dI)
v(A.dvG,B.D)
v(A.dvJ,A.dvG)
v(A.aYG,A.dvJ)
u(B.dH,[A.i8z,A.i8Y,A.i8A,A.i8B,A.i8P,A.i8G,A.i8H])
v(A.i8I,B.cS)
x(A.dvG,B.as)
w(A.dvJ,B.bh)})()
B.ck(b.typeUniverse,JSON.parse('{"Of":{"dI":["D"],"dV":[],"eW":["D"],"et":[]},"cik":{"dp":[],"aZ":[],"b":[]},"aYG":{"bh":["D","Of"],"D":[],"as":["D","Of"],"M":[],"b0":[],"as.1":"Of","bh.1":"Of","bh.0":"D","as.0":"D"}}'))
var y={a:B.K("E"),n:B.K("dO"),A:B.K("p<y>"),g:B.K("D"),o:B.K("Of"),r:B.K("aYG")}};
(a=>{a["PW/rm1d9b4lPP8TbjxoTFVccpXg="]=a.current})($__dart_deferred_initializers__);