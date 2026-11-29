((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={KL:function KL(d,e){this.a=d
this.$ti=e},bPa:function bPa(d){this.a=d
this.b=null},
jLV(d,e,f){var x
A:{if(D.hC===d||D.Au===d){x=e-f
break A}if(D.nU===d){x=e-0.5857864376269049*f
break A}if(D.a_j===d||D.a_k===d){x=e
break A}if(D.a_l===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
iS0(d,e){var x,w=B.mj(d,e,0.3333333333333333)
w.toString
x=B.mj(d,e,0.6666666666666666)
x.toString
return new B.dW([d,w,x,e])},
jbZ(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
for(x=0;x<f;){w=x*n
v=d.$1(w)
u=d.$1(w)
w=e.$1(w)
t=w.a
w=w.b
s=u.a
u=u.b;++x
r=x*n
q=d.$1(r)
p=e.$1(r)
o=p.a
p=p.b
l.push(new B.dW([v,new B.t(s+t*m,u+w*m),new B.t(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
jcw(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.jbZ(new A.i7V(),new A.i7W(),2)
case 5:return A.jbZ(new A.i7X(),new A.i7Y(),2)
case 1:return D.cPY
case 2:return B.a([A.iS0(C.jO,C.cR)],y.e)
case 3:return B.a([A.iS0(C.jO,F.wk),A.iS0(F.wk,C.cR)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.cK(x)))
v=new A.i7Z()
u=B.a([C.jO],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.t(v.$2(1-(t-1)/x,e),r))
u.push(new B.t(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.mj(s,p,0.3333333333333333)
o.toString
n=B.mj(s,p,0.6666666666666666)
n.toString
x.push(new B.dW([s,o,n,p]))}return x}},
jQ3(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aH(d,y.S)
for(x=y.e;f.length<8;){for(w=0,v=-1,u=0;u<f.length;++u){t=f[u].a
s=t[3]
t=t[0]
r=s.a-t.a
t=s.b-t.b
q=Math.sqrt(r*r+t*t)
if(q>v+1e-9){v=q
w=u}}t=f[w].a
p=t[0]
o=t[1]
n=t[2]
m=t[3]
t=o.a
s=o.b
r=(p.a+t)/2
l=(p.b+s)/2
k=n.a
j=n.b
t=(t+k)/2
s=(s+j)/2
k=(k+m.a)/2
j=(j+m.b)/2
i=(r+t)/2
h=(l+s)/2
t=(t+k)/2
s=(s+j)/2
g=new B.t((i+t)/2,(h+s)/2)
C.c.kN(f,w)
C.c.TX(f,w,B.a([new B.dW([p,new B.t(r,l),new B.t(i,h),g]),new B.dW([g,new B.t(t,s),new B.t(k,j),m])],x))}return f},
jOY(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=B.dU(8,D.dml,!1,y.S)
for(x=y.e,w=0;w<6;++w){v=D.Kl[w]
u=d[v.a]
if(u===0)continue
t=A.jQ3(A.jcw(v,e,f))
s=B.a([],x)
for(r=0;r<8;++r){q=i[r].a
p=q[0]
o=t[r].a
n=o[0]
m=q[1]
l=o[1]
k=q[2]
j=o[2]
q=q[3]
o=o[3]
s.push(new B.dW([new B.t(p.a+n.a*u,p.b+n.b*u),new B.t(m.a+l.a*u,m.b+l.b*u),new B.t(k.a+j.a*u,k.b+j.b*u),new B.t(q.a+o.a*u,q.b+o.b*u)]))}i=s}return i},
iS9(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.Kl[x]===d?1:0)
return w},
je4(d,e,f){var x,w,v=B.a([],y.n)
for(x=0;x<d.length;++x){w=d[x]
v.push(w+(e[x]-w)*f)}return v},
iRC(d){var x,w,v
for(x=d.length,w=0,v=1;v<x;++v)if(d[v]>d[w])w=v
return D.Kl[w]},
jeg(d){var x,w,v,u=A.iRC(d).a
for(x=d.length,w=0;w<x;++w){v=d[w]
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
a9M(d,e,f,g){return new A.ok(g,d,null,e?D.aBS:D.Et,null,null,0,f)},
j4P(d){var x,w,v
A:{if(d instanceof A.ok){x=d
break A}if(d instanceof B.c8){w=d.a
v=d.b
x=A.a9M(v,!1,w,D.hC)
break A}if(d instanceof G.qy){w=d.a
v=d.b
x=A.a9M(v,!1,w,D.Au)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.a9M(v,!1,w,D.nU)
break A}if(d instanceof B.ks){w=d.a
x=A.a9M(C.bH,!0,w,D.hC)
break A}x=null
break A}return x},
j4Q(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.je4(d.gajF(),e.gajF(),f)
w=B.ek(d.a,e.a,f)
v=A.iRC(x)
u=B.qc(d.c,e.c,f)
u.toString
t=d.e.a
s=t[0]
r=e.e.a
q=r[0]
p=t[1]
o=r[1]
n=t[2]
m=r[2]
t=t[3]
r=r[3]
l=d.d
if(l!=null&&e.d!=null)l=B.bs(l,e.d,f)
else l=f<0.5?l:e.d
k=A.jeg(x)
j=B.kN(d.r,e.r,f)
i=B.bs(d.w,e.w,f)
i.toString
return new A.ok(v,u,l,new B.dW([s+(q-s)*f,p+(o-p)*f,n+(m-n)*f,t+(r-t)*f]),k,j,i,w)},
iS8(d){return isFinite(d)&&d===C.i.cf(d)?""+C.i.ah(d):B.ap(d)},
yQ:function yQ(d,e){this.a=d
this.b=e},
i7V:function i7V(){},
i7W:function i7W(){},
i7X:function i7X(){},
i7Y:function i7Y(){},
i7Z:function i7Z(){},
ok:function ok(d,e,f,g,h,i,j,k){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.a=k},
dRl:function dRl(d){this.a=d},
dRi:function dRi(d,e){this.a=d
this.b=e},
dRk:function dRk(d,e,f){this.a=d
this.b=e
this.c=f},
dRj:function dRj(d,e){this.a=d
this.b=e},
dRh:function dRh(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iT:function iT(d,e){this.a=d
this.b=e},
fA:function fA(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
r6:function r6(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
dRm:function dRm(d){this.a=d},
dRn:function dRn(){},
r7:function r7(d,e,f){this.a=d
this.b=e
this.c=f},
hZ:function hZ(d,e){this.a=d
this.b=e},
bQ2:function bQ2(d,e){this.a=d
this.b=e},
uF:function uF(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l
_.y=m
_.z=n},
dSk:function dSk(d,e){this.a=d
this.b=e},
ctV:function ctV(){},
ctW:function ctW(){},
cu9:function cu9(){},
cua:function cua(){}},D,F,G,E,H
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[237],A)
D=c[465]
F=c[690]
G=c[290]
E=c[303]
H=c[261]
A.KL.prototype={
gabS(){var x,w,v,u
for(x=this.a,w=x.length,v=0;v<w;++v){u=x[v]
if(u!=null)return u}return null},
gb9(d){return this.gabS()==null},
ghx(d){return this.gabS()!=null},
gag(d){var x=this.gabS()
return x==null?B.O(B.ai()):x},
gb5(d){var x=this.a
return new A.bPa(new J.lh(x,x.length,B.aE(x).k("lh<1>")))}}
A.bPa.prototype={
B(){var x,w,v
this.b=null
for(x=this.a,w=x.$ti.c;x.B();){v=x.d
if(v==null)v=w.a(v)
if(v!=null){this.b=v
return!0}}return!1},
gK(){var x=this.b
return x==null?B.O(B.ai()):x}}
A.yQ.prototype={
a1(){return"RawCornerStyle."+this.b}}
A.ok.prototype={
gTH(){var x=this.e.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gajF(){var x=this.f
return x==null?A.iS9(this.b):x},
HD(d){var x=this,w=x.r
return new A.ok(x.b,x.c,x.d,x.e,x.f,(w==null?C.D:w).H(0,d),Math.max(x.w,0),x.a)},
gei(){var x=this.a.gfB()
return new B.J(x,x,x,x)},
a7(d){var x,w=this,v=w.a.a7(d),u=w.c.bo(0,d),t=w.d
t=t==null?null:t*d
x=w.r
if(x==null)x=null
else x=x.bo(0,d)
return new A.ok(w.b,u,t,w.e,w.f,x,w.w*d,v)},
bp(d){var x=this,w=d==null?x.a:d
return new A.ok(x.b,x.c,x.d,x.e,x.f,x.r,x.w,w)},
iu(d,e){var x=A.j4P(d)
if(x!=null)return A.j4Q(x,this,e)
return this.r2(d,e)},
iv(d,e){var x=A.j4P(d)
if(x!=null)return A.j4Q(this,x,e)
return this.qq(d,e)},
aKI(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=j.c.N(e),h=j.r,g=h==null?null:h.N(e)
if(g==null)g=C.D
x=d.bu(-f)
h=new A.dRl(j.gajF())
h=new A.dRj(new A.dRi(j,h),new A.dRk(j,Math.max(x.gcP()/2,0),h))
w=j.e.a
v=w[0]
u=w[1]
t=w[2]
s=w[3]
w=y.n
r=e===C.F?B.a([u,v,t,s],w):B.a([v,u,s,t],w)
q=g.a+f
p=g.c+f
o=g.b+f
n=g.d+f
m=[h.$4(i.a,q,o,r[0]),h.$4(i.b,p,o,r[1]),h.$4(i.d,p,n,r[2]),h.$4(i.c,q,n,r[3])]
h=m[0].nZ(0,C.af)
w=m[1].nZ(0,C.af)
l=m[2].nZ(0,C.af)
k=B.pk(x,m[3].nZ(0,C.af),l,h,w).Ex()
return new B.A(x,B.a([new B.aI(k.e,k.f),new B.aI(k.r,k.w),new B.aI(k.x,k.y),new B.aI(k.z,k.Q)],y.K))},
QL(d,e,f){var x=this.aKI(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.pk(x.a,w[3],t,v,u)},
bK3(a1,a2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=a1.a,f=a1.b,e=a1.c,d=a1.d,a0=B.a([new B.t(g,f),new B.t(e,f),new B.t(e,d),new B.t(g,d)],y.g)
d=$.K()
g=B.a([],y.v)
x=new B.aW(d.r,C.a5,null,null,g)
for(w=this.f,f=this.b,e=w==null,v=0;v<4;++v){d=(v&1)===1
if(d){u=a2[v]
t=u.a}else{u=a2[v]
t=u.b}s=d?u.b:u.a
r=new A.dRh(a0,v,t,s)
q=r.$1(C.jO)
d=q.a
u=q.b
if(v===0){d=new B.bX(d,u)
g.push(d)
u=x.f
if(u!=null)d.co(u)
d=x.e
if(d!=null)d.a.delete()
x.e=null}else{d=new B.aS(d,u)
g.push(d)
u=x.f
if(u!=null)d.co(u)
d=x.e
if(d!=null)d.a.delete()
x.e=null}p=e?A.jcw(f,t,s):A.jOY(w,t,s)
for(d=p.length,o=0;o<p.length;p.length===d||(0,B.F)(p),++o){u=p[o].a
n=u[1]
m=u[2]
l=u[3]
k=r.$1(n)
j=r.$1(m)
i=r.$1(l)
u=new B.vd(k.a,k.b,j.a,j.b,i.a,i.b)
g.push(u)
h=x.f
if(h!=null)u.co(h)
u=x.e
if(u!=null)u.a.delete()
x.e=null}}x.U(new B.ev())
return x},
ws(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.f==null&&p.b===D.hC){x=new B.aW($.K().r,C.a5,null,null,B.a([],y.v))
x.U(new B.f0(p.QL(d,e,f)))
return x}x=$.jmi()
B.jd(p)
w=x.a.get(p)
if(w==null){w=B.aq(y.z,y.i)
x.T(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bR(new B.I(v,t),e,f)
r=w.q(0,s)
if(r==null){if(w.gaa(w)>=8)w.bt(0)
q=p.aKI(new B.E(0,0,0+v,0+t),e,f)
r=p.bK3(q.a,q.b)
w.T(0,s,r)}return r.ct(new B.t(x,u))},
dF(d,e){return this.ws(d,e,0)},
hp(d){return this.dF(d,null)},
hM(d,e){return this.ws(d,e,this.a.gfB())},
oj(d){return this.hM(d,null)},
gnh(){return!0},
l6(d,e,f,g){var x=this
if(x.f==null&&x.b===D.hC)d.cr(x.QL(e,g,0),f)
else d.aB(x.ws(e,g,0),f)},
tC(d,e,f){return this.l6(d,e,f,null)},
hd(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.cW)return
x=t.b
if(x===0){if(u.f==null&&u.b===D.hC)d.cr(u.QL(e,f,0),t.jj())
else d.aB(u.ws(e,f,0),t.jj())
return}if(u.f==null&&u.b===D.hC){x=u.QL(e,f,-t.gqp())
w=u.QL(e,f,t.gfB())
$.K()
v=B.L()
v.r=t.a.gu()
d.tm(x,w,v)
return}d.aB(u.ws(e,f,-(x*t.d)/2),t.jj())},
R(d,e){return this.hd(d,e,null)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.ok&&e.a.i(0,x.a)&&e.b===x.b&&e.c.i(0,x.c)&&e.e.i(0,x.e)&&e.d==x.d&&B.c_(e.f,x.f)&&J.B(e.r,x.r)&&e.w===x.w},
ga2(d){var x=this,w=x.f
if(w==null)w=null
else w=B.cB(w)
return B.aP(x.a,x.b,x.c,x.e,x.d,w,x.r,x.w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
E(d){var x,w,v=this,u=v.e.a,t=u[0],s=u[1],r=u[2],q=u[3]
u=B.a([],y.s)
if(t>=1)u.push("topStart")
if(s>=1)u.push("topEnd")
if(r>=1)u.push("bottomStart")
if(q>=1)u.push("bottomEnd")
if(v.gTH())x="full"
else{w=v.c
x=u.length===0?w.E(0):w.E(0)+", full at "+C.c.aM(u,", ")}return"RawCornerBorder("+v.b.b+", "+x+", "+v.a.E(0)+")"}}
A.iT.prototype={
a1(){return"RawCorner."+this.b}}
A.fA.prototype={
gaKH(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.d)},
gb9(d){var x=this
return x.a==null&&x.b==null&&x.c==null&&x.d==null},
ap9(d){var x,w,v,u=this,t=u.a
if(t==null)t=d.a
x=u.b
if(x==null)x=d.b
w=u.c
if(w==null)w=d.c
v=u.d
return new A.fA(t,x,w,v==null?d.d:v)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.fA&&e.a==w.a&&e.b==w.b&&e.c==w.c&&e.d==w.d
else x=!0
return x},
ga2(d){var x=this
return B.aP(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
kC(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.A("topStart",t.a),new B.A("topEnd",t.b),new B.A("bottomStart",t.c),new B.A("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCorners("+C.c.aM(s,", ")+")"},
E(d){return this.kC()}}
A.r6.prototype={
qW(d){var x,w=this
switch(d.a){case 0:x=0
break
case 1:x=w.b
break
case 2:x=w.c
break
case 3:x=w.d
break
case 4:x=w.e
break
case 5:x=w.f
break
case 6:x=1/0
break
default:x=null}return x},
aQx(d,e){var x,w,v,u=this,t=d===D.bO
if(t||d===D.ec)x=C.bH
else{x=u.qW(d)
x=B.e8(new B.aI(x,x))}w=t?D.aBS:D.Et
v=t?u.r:null
return new A.ok(u.a,x,v,w,u.w,null,0,e)},
Sa(d){return this.aQx(d,C.o)},
aQy(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=d.a
if(j==null)j=D.ec
x=d.b
if(x==null)x=D.ec
w=d.c
if(w==null)w=D.ec
v=d.d
if(v==null)v=D.ec
if(j===x&&x===w&&w===v)return k.aQx(j,e)
u=new A.dRm(k)
t=new A.dRn()
s=C.c.m(B.a([j,x,w,v],y.U),D.bO)
r=u.$1(j)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(j)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:null
return new A.ok(k.a,new H.jE(r,q,p,u),l,new B.dW([o,n,m,t]),k.w,null,0,e)},
y7(d){return this.aQy(d,C.o)},
Lr(d,e,f,g,h){var x=this,w=e==null?x.b:e,v=h==null?x.c:h,u=g==null?x.d:g,t=f==null?x.e:f,s=d==null?x.f:d
return new A.r6(x.a,w,v,u,t,s,x.r,x.w)},
aRw(d){var x=null
return this.Lr(x,d,x,x,x)},
aRF(d){var x=null
return this.Lr(x,x,x,x,d)},
aRC(d){var x=null
return this.Lr(x,x,x,d,x)},
aRA(d){var x=null
return this.Lr(x,x,d,x,x)},
aRv(d){var x=null
return this.Lr(d,x,x,x,x)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.r6&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.c_(e.w,w.w)
else x=!0
return x},
ga2(d){var x=this,w=x.w
if(w==null)w=null
else w=B.cB(w)
return B.aP(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.r7.prototype={
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.r7&&e.a.i(0,w.a)&&e.b==w.b&&e.c==w.c
else x=!0
return x},
ga2(d){return B.aP(this.a,this.b,this.c,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.hZ.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.hZ&&e.a===this.a&&e.b===this.b},
ga2(d){return B.aP(this.a,this.b,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
E(d){var x=this.a,w=this.b
return x===w?"RawBand.fixed("+A.iS8(x)+")":"RawBand("+A.iS8(x)+", "+A.iS8(w)+")"}}
A.bQ2.prototype={
a1(){return"RawCornerFreedom."+this.b}}
A.uF.prototype={
c2J(d){var x,w,v,u,t,s,r,q,p=this.z
if(p==null||p.m(0,d))return d
for(x=p.gb5(p),w=d.a,v=null;x.B();){u=x.gK()
if(v==null){v=u
continue}t=u.a
s=Math.abs(t-w)
r=v.a
q=Math.abs(r-w)
if(s>=q)t=s===q&&t>r
else t=!0
if(t)v=u}v.toString
return v},
tg(d,e,f){return this.bhd(d,e).a},
bhd(d,e){var x,w,v,u,t
if(d==null||d.gb9(0))return new B.A(e,D.Z_)
x=B.a([],y.L)
w=new A.dSk(this,x)
switch(this.y.a){case 0:if(d.ap9(e).i(0,e))return new B.A(e,D.Z_)
return new B.A(e,D.cNF)
case 1:v=d.ap9(e)
u=y.o
if(B.by(new A.KL(v.gaKH(),u),u.k("aN.E")).a>1)return new B.A(e,D.cTN)
t=B.hX(new A.KL(v.gaKH(),u))
if(t==null||v.i(0,e))return new B.A(e,D.Z_)
w=w.$1(t)
w.toString
return new B.A(new A.fA(w,w,w,w),x)
case 2:return new B.A(new A.fA(w.$1(d.a),w.$1(d.b),w.$1(d.c),w.$1(d.d)).ap9(e),x)}},
c2K(d){var x,w,v,u,t=this.a
if(t.m(0,d))return d
for(x=0;x<3;++x){w=D.cUc[x]
if(!C.c.m(w,d))continue
for(v=C.c.gb5(w);v.B();){u=v.gK()
if(t.m(0,u))return u}}return t.gag(0)},
wD(d,e,f){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=p.c2K(o.a),m=p.b
m=C.i.J(Math.max(o.b,0),m.a,m.b)
x=p.c
x=C.i.J(Math.max(o.c,0),x.a,x.b)
w=p.d
w=C.i.J(Math.max(o.d,0),w.a,w.b)
v=p.e
v=C.i.J(Math.max(o.e,0),v.a,v.b)
u=p.f
u=C.i.J(Math.max(o.f,0),u.a,u.b)
t=o.r
if(!(t==null||p.r==null)){s=p.r
s=C.i.J(t,s.a,s.b)
t=s}s=p.w
if(s==null||e.b==null)s=null
else{r=e.b
r.toString
s=C.i.J(Math.max(r,0),s.a,s.b)}r=p.x
if(r==null||e.c==null)r=null
else{q=e.c
q.toString
r=C.i.J(Math.max(q,0),r.a,r.b)}return new A.r7(new A.r6(n,m,x,w,v,u,t,null),s,r)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.uF&&B.o2(e.a,w.a)&&e.b.i(0,w.b)&&e.c.i(0,w.c)&&e.d.i(0,w.d)&&e.e.i(0,w.e)&&e.f.i(0,w.f)&&J.B(e.r,w.r)&&J.B(e.w,w.w)&&J.B(e.x,w.x)&&e.y===w.y&&B.o2(e.z,w.z)
else x=!0
return x},
ga2(d){var x=this,w=B.bPe(x.a),v=x.z
v=v==null?null:B.bPe(v)
return B.aP(w,x.b,x.c,x.d,x.e,x.f,x.r,x.w,x.x,x.y,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.ctV.prototype={}
A.ctW.prototype={}
A.cu9.prototype={}
A.cua.prototype={}
var z=a.updateTypes(["aI(iT)","q(iT)","iT?(iT?)"])
A.i7V.prototype={
$1(d){return new B.t(1-Math.sin(d),1-Math.cos(d))},
$S:293}
A.i7W.prototype={
$1(d){return new B.t(-Math.cos(d),Math.sin(d))},
$S:293}
A.i7X.prototype={
$1(d){return new B.t(Math.cos(d),Math.sin(d))},
$S:293}
A.i7Y.prototype={
$1(d){return new B.t(-Math.sin(d),Math.cos(d))},
$S:293}
A.i7Z.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cf(e*d)/e},
$S:13}
A.dRl.prototype={
$2(d,e){var x,w,v,u,t
for(x=this.a,w=0,v=0;v<6;++v){u=D.Kl[v]
t=x[u.a]
if(t!==0)w+=t*A.jLV(u,d,e)}return w},
$S:13}
A.dRi.prototype={
$2(d,e){if(d<=0)return 0
return Math.max(Math.max(this.b.$2(d,e),Math.min(d,this.a.w)),0)},
$S:13}
A.dRk.prototype={
$1(d){var x=this.a.d,w=this.b
return x==null?w:Math.min(w,Math.max(B.eI(this.c.$2(x,d)),0))},
$S:5}
A.dRj.prototype={
$4(d,e,f,g){var x=this.a,w=new B.aI(x.$2(d.a,e),x.$2(d.b,f))
g=C.i.J(g,0,1)
if(g===0)return w
x=this.b
x=B.KZ(w,new B.aI(x.$1(e),x.$1(f)),g)
x.toString
return x},
$S:695}
A.dRh.prototype={
$1(d){var x=this,w=x.b
return x.a[w].aF(0,D.cVh[w].bo(0,d.a*x.c)).aF(0,D.cLE[w].bo(0,d.b*x.d))},
$S:238}
A.dRm.prototype={
$1(d){var x
if(d===D.ec||d===D.bO)x=C.af
else{x=this.a.qW(d)
x=new B.aI(x,x)}return x},
$S:z+0}
A.dRn.prototype={
$1(d){return d===D.bO?1:0},
$S:z+1}
A.dSk.prototype={
$1(d){var x,w
if(d==null)return null
x=this.a.c2J(d)
if(x!==d){w=d.b
this.b.push(new B.A("corner "+w,"holds corner "+w+" to "+x.b+", the nearest step it allows"))}return x},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.KL,B.aN)
v(B.a_,[A.bPa,A.ctW,A.ctV,A.cua,A.hZ,A.cu9])
v(B.er,[A.yQ,A.iT,A.bQ2])
v(B.cj,[A.i7V,A.i7W,A.i7X,A.i7Y,A.dRk,A.dRj,A.dRh,A.dRm,A.dRn,A.dSk])
v(B.d9,[A.i7Z,A.dRl,A.dRi])
w(A.ok,B.cr)
w(A.fA,A.ctW)
w(A.r6,A.ctV)
w(A.r7,A.cua)
w(A.uF,A.cu9)
x(A.ctV,B.bz)
x(A.ctW,B.bz)
x(A.cu9,B.bz)
x(A.cua,B.bz)})()
B.bO(b.typeUniverse,JSON.parse('{"KL":{"aN":["1"],"aN.E":"1"},"ok":{"cr":[],"dP":[]}}'))
B.jp(b.typeUniverse,JSON.parse('{"bPa":1}'))
var y=(function rtii(){var x=B.G
return{_:x("rt"),g:x("o<t>"),v:x("o<ed>"),K:x("o<aI>"),U:x("o<iT>"),F:x("o<yQ>"),L:x("o<+(n,n)>"),e:x("o<+(t,t,t,t)>"),s:x("o<n>"),n:x("o<q>"),d:x("o<iT?>"),o:x("KL<iT>"),i:x("oi"),z:x("+(I,p0?,q)"),S:x("+(t,t,t,t)")}})();(function constants(){var x=a.makeConstList
D.cLE=x([C.jO,C.cR,E.Ov,E.nR],y.g)
D.hC=new A.yQ(0,"round")
D.Au=new A.yQ(1,"continuous")
D.nU=new A.yQ(2,"bevel")
D.a_j=new A.yQ(3,"notch")
D.a_k=new A.yQ(4,"step")
D.a_l=new A.yQ(5,"concave")
D.Kl=x([D.hC,D.Au,D.nU,D.a_j,D.a_k,D.a_l],y.F)
D.dij=new B.A("corners fixed","ignores a corners override: its corners are fixed")
D.cNF=x([D.dij],y.L)
D.d9u=new B.t(0.72,0)
D.d9R=new B.t(0.44,0)
D.awU=new B.t(0.22,0.22)
D.dmf=new B.dW([C.jO,D.d9u,D.d9R,D.awU])
D.d8L=new B.t(0,0.44)
D.d90=new B.t(0,0.72)
D.dmg=new B.dW([D.awU,D.d8L,D.d90,C.cR])
D.cPY=x([D.dmf,D.dmg],y.e)
D.Z_=x([],y.L)
D.cD=new A.iT(1,"extraSmall")
D.ap=new A.iT(2,"small")
D.ar=new A.iT(3,"medium")
D.c8=new A.iT(4,"large")
D.fk=new A.iT(5,"extraLarge")
D.dih=new B.A("corners mixed","ignores a corners override whose corners differ: it takes one step on every corner")
D.cTN=x([D.dih],y.L)
D.cP9=x([D.hC,D.Au],y.F)
D.cJR=x([D.nU,D.a_j,D.a_k],y.F)
D.cPa=x([D.a_l],y.F)
D.cUc=x([D.cP9,D.cJR,D.cPa],B.G("o<U<yQ>>"))
D.cVh=x([C.cR,E.Ov,E.nR,C.jO],y.g)
D.Et=new B.dW([0,0,0,0])
D.ec=new A.iT(0,"none")
D.bO=new A.iT(6,"full")
D.nT=new A.bQ2(2,"perCorner")
D.dd3=new A.bQ2(1,"uniform")
D.aBS=new B.dW([1,1,1,1])
D.dml=new B.dW([C.M,C.M,C.M,C.M])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"k0i","jmi",()=>B.lm("RawCornerBorder paths",B.G("eF<+(I,p0?,q),oi>")))})()};
(a=>{a["929v+uetAtL7pD9HAum3T11aocg="]=a.current})($__dart_deferred_initializers__);