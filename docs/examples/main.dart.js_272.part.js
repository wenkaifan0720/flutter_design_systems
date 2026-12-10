((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,C,D,A={kT:function kT(){},
kyM(d){d.q(y.b)
return D.D},
Tt:function Tt(d,e){this.a=d
this.b=e},
bjQ:function bjQ(d,e){this.a=d
this.b=e},
cja:function cja(d,e){this.a=d
this.b=e},
hf:function hf(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.f=h
_.r=i
_.w=j
_.x=k},
Tm:function Tm(d){this.a=d
this.b=null},
eJK:function eJK(d){this.a=d},
eJL:function eJL(d,e){this.a=d
this.b=e},
d7m:function d7m(){},
kQZ(d){var x=d.cN(y.e)
return x==null?null:x.f},
kR_(d,e){var x,w,v
if(e<=0)return d
x=new A.enI(e)
w=d.r
v=d.w
return d.asn(w.o8(x.$1(w.d)),v.o8(x.$1(v.d)))},
bel:function bel(d,e,f){this.c=d
this.d=e
this.a=f},
enI:function enI(d){this.a=d},
enH:function enH(d,e){this.a=d
this.b=e},
lc4(d,e,f,g){var x,w,v,u,t=g==null,s=t?null:g.r
if(s==null)s=D.D
x=t?null:g.f
if(x==null)x=D.D
w=Math.max(s.a,x.a)+f.a+d
v=Math.max(s.b,x.b)+f.b+d
t=Math.max(s.c,x.c)
u=Math.max(s.d,x.d)
return new C.F(w,v,Math.max(w,e.a-(t+f.c+d)),Math.max(v,e.b-(u+f.d+d)))},
kFw(d,e,f,g,h){var x,w=f.a,v=f.c,u=A.b2q(d,e,w,v,g),t=A.b2q(d,e,w.gYR(),v,g)
if(f.r===B.qj)x=h==null||h>=u-0.5?1/0:h
else{x=f.f
x=h==null?x:Math.min(h,x)}return u<x&&t>u?w.gYR():w},
b2q(d,e,f,g,h){var x,w=h===D.N
switch(f.a){case 0:x=e.d-d.d-g
break
case 1:x=d.b-e.b-g
break
case 2:x=w?d.a-e.a-g:e.c-d.c-g
break
case 3:x=w?e.c-d.c-g:d.a-e.a-g
break
default:x=null}return J.Da(x,0,1/0)},
kFv(d,e,f,g,h){var x=A.b2q(d,e,f,g,h)
return f===B.ch||f===B.cE?new C.y(e.c-e.a,x):new C.y(x,e.d-e.b)},
m3V(d,e,f,g,h,i,j,a0){var x,w,v,u,t,s,r,q=a0===D.N,p=e.c,o=e.a,n=e.d,m=e.b,l=new C.y(p-o,n-m).i(0,D.r),k=i===B.ch
if(k||i===B.cE){x=k?n+h:m-h-j.b
w=q?o:p-j.a
if(q)o=p-j.a
switch(d.a){case 0:p=w
break
case 1:p=e.gbD().a-j.a/2
break
case 2:p=o
break
default:p=null}if((l||g)&&d!==B.nr){n=f.a
v=p>=n&&p+j.a<=f.c
m=p===w?o:w
u=!v&&m>=n&&m+j.a<=f.c?m:p}else u=p}else{u=i===B.a6l===q?o-h-j.a:p+h
switch(d.a){case 0:p=m
break
case 1:p=e.gbD().b-j.b/2
break
case 2:p=n-j.b
break
default:p=null}if(l&&d!==B.nr){k=f.b
v=p>=k&&p+j.b<=f.d
if(d===B.d6)m=n-j.b
x=!v&&m>=k&&m+j.b<=f.d?m:p}else x=p}t=f.c-j.a
s=f.d-j.b
p=f.a
if(t<p)u=q?p:t
else u=D.i.K(u,p,t)
r=f.b
return new C.r(u,s<r?r:D.i.K(x,r,s))},
bjK:function bjK(d,e,f,g,h,i,j,k,l,m){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.x=k
_.y=l
_.z=m},
kUy(){var x,w
if(!E.kyH())return!1
E.kyF()
x=E.bjz($.aD.CW$.d).c
if(x===F.a68)return!1
w=x===F.a67
if(!w)$.aD.CW$.toString
return w}},B,E,F
J=c[1]
C=c[0]
D=c[2]
A=a.updateHolder(c[309],A)
B=c[372]
E=c[312]
F=c[333]
A.kT.prototype={
uO(d,e){return null},
I(d){return"PopEntry canPop: false, onPopInvoked: "+C.ay(this.gclj())}}
A.Tt.prototype={
a6(){return"RawPopoverSide."+this.b},
gYR(){switch(this.a){case 0:var x=B.cE
break
case 1:x=B.ch
break
case 2:x=B.TH
break
case 3:x=B.a6l
break
default:x=null}return x}}
A.bjQ.prototype={
a6(){return"RawPopoverAlign."+this.b}}
A.cja.prototype={
a6(){return"RawPopoverFit."+this.b}}
A.hf.prototype={
i(d,e){var x=this
if(e==null)return!1
return e instanceof A.hf&&e.a===x.a&&e.b===x.b&&e.c===x.c&&e.d===x.d&&e.f===x.f&&e.r===x.r&&e.w===x.w&&e.x===x.x},
ga3(d){var x=this
return C.aF(x.a,x.b,x.c,x.d,!0,x.f,x.r,x.w,x.x,D.a,D.a,D.a,D.a,D.a,D.a,D.a,D.a,D.a,D.a,D.a)}}
A.Tm.prototype={
oQ(d){var x=this
if(d==x.b)return
x.pU()
if(d==null)return
d.b6O(x)
x.b=d
$.kyC.push(x)},
pU(){var x=this,w=x.b
if(w!=null)w.axX(x)
x.b=null
D.e.au($.kyC,x)},
ga72(){return B.b54},
uO(d,e){var x=this.b
if(d||x==null)return
if(D.e.avt($.kyC,new A.eJK(x))!==this)return
C.kM(new A.eJL(this,x))}}
A.d7m.prototype={
gt(){return!1},
am(d){},
a0(d){},
$iZ:1}
A.bel.prototype={
h(d){var x=A.kQZ(d)
if(x==null)return this.d.$2(d,0)
return new C.bw(new A.enH(this,x),null,x,null)}}
A.bjK.prototype={
lV(d){var x,w,v,u,t=this,s=t.r
if(s.w){x=t.f
x=x===B.ch||x===B.cE}else x=!1
if(!x){s=t.x
return new C.E(0,s.a,0,s.b)}x=t.b
x=x.c-x.a
w=t.x
v=w.a
u=D.i.K(x,0,v)
return new C.E(u,D.i.K(Math.max(x,s.x),u,v),0,w.b)},
lx(d,e){var x,w,v,u,t=this,s=t.z
if(s!=null)x=s.$1(e)
else{w=t.r
w=w.w&&w.b===B.d6
v=t.r
x=A.m3V(v.b,t.b,t.c,w,v.c,t.f,e,t.w)}w=t.y
if(w!=null){v=x.a
u=x.b
w.st(new C.F(v,u,v+e.a,u+e.b))}return x},
jV(d){var x=this
return!x.b.i(0,d.b)||!x.c.i(0,d.c)||!J.z(x.d,d.d)||!J.z(x.e,d.e)||x.f!==d.f||!x.r.i(0,d.r)||x.w!==d.w||!x.x.i(0,d.x)||x.y!=d.y||!J.z(x.z,d.z)}}
var z=a.updateTypes(["~(A,a0?)","A(Tm)"])
A.eJK.prototype={
$1(d){return d.b===this.a},
$S:z+1}
A.eJL.prototype={
$0(){var x=this.a
if(x.b===this.b)x.a.$0()},
$S:0}
A.enI.prototype={
$1(d){return Math.max(0,d-this.a)},
$S:4}
A.enH.prototype={
$2(d,e){var x,w=this.a,v=w.c.b
if(v==null)x=null
else{v=v.d
v===$&&C.m()
v=v.gb3()
x=v==null?null:v.c.gb6()}v=x instanceof C.C?this.b.cgl(x):0
return w.d.$2(d,v)},
$S:9};(function installTearOffs(){var x=a._instance_2u
x(A.Tm.prototype,"gclj","uO",0)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.a0,[A.kT,A.hf,A.d7m])
x(C.fc,[A.Tt,A.bjQ,A.cja])
w(A.Tm,A.kT)
x(C.cT,[A.eJK,A.enI])
w(A.eJL,C.dH)
w(A.bel,C.j)
w(A.enH,C.dJ)
w(A.bjK,C.tT)})()
C.cl(b.typeUniverse,JSON.parse('{"lvq":{"aE":[],"aP":[],"b":[]},"Tm":{"kT":["a0?"]},"d7m":{"Z":[]},"bel":{"j":[],"b":[]}}'))
C.jS(b.typeUniverse,JSON.parse('{"kT":1}'))
var y={e:C.K("bek"),b:C.K("lvq")};(function constants(){B.b54=new A.d7m()
B.aNI=new E.Cp(7,"drag")
B.d6=new A.bjQ(0,"start")
B.nr=new A.bjQ(1,"center")
B.wF=new A.bjQ(2,"end")
B.d0=new A.cja(0,"scroll")
B.qj=new A.cja(1,"whole")
B.ch=new A.Tt(0,"below")
B.cE=new A.Tt(1,"above")
B.TH=new A.Tt(3,"end")
B.a6l=new A.Tt(2,"start")})();(function staticFields(){$.kyC=C.a([],C.K("p<Tm>"))})()};
(a=>{a["usQmlK87XeqObVHcIiFqvD2EFNA="]=a.current})($__dart_deferred_initializers__);