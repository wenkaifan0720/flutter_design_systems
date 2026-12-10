((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
x8(d,e,f,g,h,i){return new A.ciK(i,h,d,f,g,e,null)},
ciK:function ciK(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
Oj:function Oj(d,e,f){this.dq$=d
this.a8$=e
this.a=f},
aYY:function aYY(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.H=d
_.W=e
_.T=f
_.ac=g
_.ai=h
_.ar=i
_.aw=null
_.ci$=j
_.X$=k
_.br$=l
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
i9r:function i9r(){},
i9Q:function i9Q(){},
i9s:function i9s(){},
i9t:function i9t(d){this.a=d},
i9H:function i9H(d){this.a=d},
i9y:function i9y(){},
i9z:function i9z(){},
i9A:function i9A(d,e){this.a=d
this.b=e},
dw4:function dw4(){},
dw7:function dw7(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[325]
A=a.updateHolder(c[274],A)
A.ciK.prototype={
aE(d){var x=this,w=new A.aYY(x.e,x.f,x.r,x.w,d.q(y.n).w,x.x,0,null,null,new B.bb(),B.aV())
w.aD()
return w},
aW(d,e){var x=this
y.r.a(e)
e.snZ(x.e)
e.sawk(x.f)
e.si2(x.r)
e.sXi(x.w)
e.ar=x.x
e.sbY(d.q(y.n).w)}}
A.Oj.prototype={}
A.aYY.prototype={
snZ(d){if(d===this.H)return
this.H=d
this.ad()},
sawk(d){if(d===this.W)return
this.W=d
this.ad()},
si2(d){if(d===this.T)return
this.T=d
this.ad()},
sXi(d){if(d===this.ac)return
this.ac=d
this.ad()},
sbY(d){if(d===this.ai)return
this.ai=d
this.ad()},
eJ(d){if(!(d.b instanceof A.Oj))d.b=new A.Oj(null,null,C.M)},
gamp(){var x,w,v,u,t,s,r=this.ia(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.J)(r),++v){t=r[v]
s=C.an.dH(t.dy,1/0,t.gaB())
x+=s
w=Math.max(w,s)}q=this.ac?w*u:x
return q+this.H*Math.max(0,u-1)},
gaFa(){return C.e.b5(this.ia(),0,new A.i9r())},
b0(d){return C.e.b5(this.ia(),0,new A.i9Q())},
aR(d){return this.gamp()},
aQ(d){return this.aBn(d)},
aV(d){return this.aBn(d)},
aBn(d){var x,w,v=this,u=v.ia()
if(u.length===0)return 0
if(v.gamp()<=d)return C.e.b5(u,0,new A.i9s())
x=C.e.b5(u,0,new A.i9t(isFinite(d)?d:v.gaFa()))
w=u.length
return x+v.W*Math.max(0,w-1)},
ih(d){return this.ut(d)},
ca(d){return this.aBo(d,!0)},
bE(){this.fy=this.aBo(y.a.a(B.L.prototype.ga1.call(this)),!1)},
aBo(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.ia()
if(b1.length===0)return new B.y(B.ab(0,b2.a,b2.b),B.ab(0,b2.c,b2.d))
x=b2.b
w=a9.gamp()
v=w>x+1e-10
u=new A.i9H(b3)
t=a9.ai===C.I
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ac){q=b1.length
p=(r-a9.H*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.J)(b1),++m){l=b1[m]
if(n)k=B.da(b0,p)
else{j=C.an.dH(l.dy,1/0,l.gaB())
k=new B.E(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aC(new B.y(r,C.e.b5(q,0,new A.i9y())))
if(!b3){o=C.e.b5(q,0,new A.i9z())
k=b1.length
h=a9.H
g=k-1
f=i.a
e=Math.max(0,f-(o+h*Math.max(0,g)))
if(n)d=new B.B(0,h)
else{switch(a9.T.a){case 0:o=new B.B(0,h)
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
for(o=D.ag(b1,0,y.g),n=J.a_(o.a),o=o.b,k=new D.ae(n,o),h=i.b,g=y.o,a2=a0;k.C();){a3=k.c
a3=a3>=0?new B.B(o+a3,n.gM()):B.P(B.a8())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.r(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaFa()
a6=B.da(b0,r)
for(q=B.aI(b1).k("d5<1>"),o=new B.d5(b1,q),o=new B.cV(o,o.gae(0),q.k("cV<ch.E>")),n=!b3,q=q.k("ch.E"),k=y.o,a7=0;o.C();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.r(0,a7)}a7+=a4.b+a9.W}i=b2.aC(new B.y(r,a7-a9.W))}if(!b3&&a9.aw!==v){q=a9.aw
a9.aw=v
a8=a9.ar
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.ek.T$.push(new A.i9A(a8,v))}return i},
R(d,e){return this.hB(d,e)},
cV(d,e){return this.hM(d,e)}}
A.dw4.prototype={
aM(d){var x,w,v
this.dI(d)
x=this.X$
for(w=y.o;x!=null;){x.aM(d)
v=x.b
v.toString
x=w.a(v).a8$}},
aq(){var x,w,v
this.dJ()
x=this.X$
for(w=y.o;x!=null;){x.aq()
v=x.b
v.toString
x=w.a(v).a8$}}}
A.dw7.prototype={}
var z=a.updateTypes(["q(q)"])
A.i9r.prototype={
$2(d,e){return Math.max(d,e.a2(C.an,1/0,e.gaB()))},
$S:29}
A.i9Q.prototype={
$2(d,e){return Math.max(d,e.a2(C.aY,1/0,e.gb7()))},
$S:29}
A.i9s.prototype={
$2(d,e){return Math.max(d,e.a2(C.b5,1/0,e.gbd()))},
$S:29}
A.i9t.prototype={
$2(d,e){return d+e.a2(C.b5,this.a,e.gbd())},
$S:29}
A.i9H.prototype={
$2(d,e){var x
if(this.a)x=d.a2(C.aD,e,d.gcg())
else{d.bv(e,!0)
x=d.gJ()}return x},
$S:44}
A.i9y.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:177}
A.i9z.prototype={
$2(d,e){return d+e.a},
$S:177}
A.i9A.prototype={
$1(d){return this.a.$1(this.b)},
$S:5};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.aYY.prototype,"gb7","b0",0)
x(w,"gaB","aR",0)
x(w,"gbf","aQ",0)
x(w,"gbd","aV",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.ciK,B.dj)
v(A.Oj,B.dx)
v(A.dw4,B.C)
v(A.dw7,A.dw4)
v(A.aYY,A.dw7)
u(B.dJ,[A.i9r,A.i9Q,A.i9s,A.i9t,A.i9H,A.i9y,A.i9z])
v(A.i9A,B.cT)
x(A.dw4,B.al)
w(A.dw7,B.be)})()
B.cl(b.typeUniverse,JSON.parse('{"Oj":{"dx":["C"],"dR":[],"eM":["C"],"eq":[]},"ciK":{"dj":[],"aY":[],"b":[]},"aYY":{"be":["C","Oj"],"C":[],"al":["C","Oj"],"L":[],"b_":[],"al.1":"Oj","be.1":"Oj","be.0":"C","al.0":"C"}}'))
var y={a:B.K("E"),n:B.K("dP"),A:B.K("p<y>"),g:B.K("C"),o:B.K("Oj"),r:B.K("aYY")}};
(a=>{a["b/GykXewO5T/70oY6iqoEuioh9A="]=a.current})($__dart_deferred_initializers__);