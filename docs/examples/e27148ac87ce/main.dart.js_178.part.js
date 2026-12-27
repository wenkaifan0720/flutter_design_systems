((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
vf5(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.bg([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
wi_(d,e,f){var x
A:{if(D.d5===d||D.rr===d){x=e-f
break A}if(D.wq===d){x=e-0.5857864376269049*f
break A}if(D.acU===d||D.acV===d){x=e
break A}if(D.awr===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
ui7(d,e){var x,w=B.on(d,e,0.3333333333333333)
w.toString
x=B.on(d,e,0.6666666666666666)
x.toString
return new B.bg([d,w,x,e])},
va4(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.bg([v,new B.q(s+t*m,u+w*m),new B.q(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
vc3(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.va4(new A.rwA(),new A.rwB(),2)
case 5:return A.va4(new A.rwC(),new A.rwD(),2)
case 1:return D.f1D
case 2:return B.a([A.ui7(C.kD,C.e6)],y.e)
case 3:return B.a([A.ui7(C.kD,G.Ee),A.ui7(G.Ee,C.e6)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.co(x)))
v=new A.rwE()
u=B.a([C.kD],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.q(v.$2(1-(t-1)/x,e),r))
u.push(new B.q(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.on(s,p,0.3333333333333333)
o.toString
n=B.on(s,p,0.6666666666666666)
n.toString
x.push(new B.bg([s,o,n,p]))}return x}},
wpw(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aD(d,y.S)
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
g=new B.q((i+t)/2,(h+s)/2)
C.d.ls(f,w)
C.d.a3O(f,w,B.a([new B.bg([p,new B.q(r,l),new B.q(i,h),g]),new B.bg([g,new B.q(t,s),new B.q(k,j),m])],x))}return f},
wmJ(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.f2(8,D.hcz,!1,y.S)
for(x=y.e,w=J.cF(d),v=0;v<6;++v){u=D.a75[v]
t=w.v(d,u.a)
if(t===0)continue
s=A.wpw(A.vc3(u,e,f))
r=B.a([],x)
for(q=0;q<8;++q){p=h[q].a
o=p[0]
n=s[q].a
m=n[0]
l=p[1]
k=n[1]
j=p[2]
i=n[2]
p=p[3]
n=n[3]
r.push(new B.bg([new B.q(o.a+m.a*t,o.b+m.b*t),new B.q(l.a+k.a*t,l.b+k.b*t),new B.q(j.a+i.a*t,j.b+i.b*t),new B.q(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
rCb(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.a75[x]===d?1:0)
return w},
ui4(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cF(d),w=J.cF(e),v=0;v<x.gad(d);++v)u.push(x.v(d,v)+(w.v(e,v)-x.v(d,v))*f)
return u},
auV(d){var x,w,v
for(x=J.cF(d),w=0,v=1;v<x.gad(d);++v)if(x.v(d,v)>x.v(d,w))w=v
return D.a75[w]},
htP(d){var x,w,v,u=A.auV(d).a
for(x=J.cF(d),w=0;w<x.gad(d);++w){v=x.v(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
yH(d,e,f,g,h){var x=null
return new A.pg(h,x,d,f,e?D.brX:D.LU,x,x,x,0,g)},
a0R(d){var x,w,v,u=null
A:{if(d instanceof A.pg){x=d
break A}if(d instanceof B.cS){w=d.a
v=d.b
x=A.yH(v,!1,u,w,D.d5)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.yH(v,!1,u,w,D.rr)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.yH(v,!1,u,w,D.wq)
break A}if(d instanceof B.og){w=d.a
x=A.yH(C.bF,!0,u,w,D.d5)
break A}x=u
break A}return x},
uRM(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.ui4(d.gavo(),e.gavo(),f)
if(d.gaOR()||e.gaOR()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.ui4(d.aXg(v),e.aXg(v),f))
u=C.d.cI(w,new A.jIm())
t=B.hX(d.a,e.a,f)
s=A.auV(x)
r=A.auV(w[0])
q=A.auV(w[1])
p=A.auV(w[2])
o=A.auV(w[3])
n=B.wk(d.d,e.d,f)
n.toString
m=A.vf5(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bM(l,e.e,f)
else l=f<0.5?l:e.e
k=A.htP(x)
if(u)w=null
j=B.ug(d.x,e.x,f)
i=B.bM(d.y,e.y,f)
i.toString
return new A.pg(s,new A.em4(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.hX(d.a,e.a,f)
t=A.auV(x)
s=B.wk(d.d,e.d,f)
s.toString
r=A.vf5(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bM(q,e.e,f)
else q=f<0.5?q:e.e
p=A.htP(x)
o=B.ug(d.x,e.x,f)
n=B.bM(d.y,e.y,f)
n.toString
return new A.pg(t,null,s,q,r,p,null,o,n,w)},
vS_(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.by(d[x],e[x]))return!1
return!0},
TL:function TL(d,e){this.a=d
this.b=e},
rwA:function rwA(){},
rwB:function rwB(){},
rwC:function rwC(){},
rwD:function rwD(){},
rwE:function rwE(){},
em4:function em4(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
jIv:function jIv(){},
pg:function pg(d,e,f,g,h,i,j,k,l,m){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.x=k
_.y=l
_.a=m},
jIr:function jIr(){},
jIm:function jIm(){},
jIq:function jIq(){},
jIn:function jIn(d,e){this.a=d
this.b=e},
jIp:function jIp(d,e,f){this.a=d
this.b=e
this.c=f},
jIo:function jIo(d,e){this.a=d
this.b=e},
jIl:function jIl(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
jIs:function jIs(){},
op:function op(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
jIt:function jIt(d){this.a=d},
jIu:function jIu(){},
fCM:function fCM(){},
fCN:function fCN(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[334],A)
D=c[1069]
E=c[755]
G=c[996]
H=c[385]
F=c[481]
A.TL.prototype={
ab(){return"RawCornerStyle."+this.b}}
A.em4.prototype={
gaS3(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb1(d){return C.d.cI(this.gaS3(),new A.jIv())},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.em4&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
gaa(d){var x=this
return B.aZ(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
of(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.ap(s,", ")+")"},
W(d){return this.of()}}
A.pg.prototype={
gC4(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gavo(){var x=this.r
return x==null?A.rCb(this.b):x},
gaOR(){if(this.w==null){var x=this.c
x=x==null?null:x.gb1(0)
x=x===!1}else x=!0
return x},
aXg(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gaS3()[d]
if(w!=null)return A.rCb(w)
return this.gavo()},
gas_(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.d5){w=x.c
w=w==null?null:C.d.cI(w.gaS3(),new A.jIr())
w=w!==!1}return w},
b2g(d,e){var x=this,w=x.x
return new A.pg(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.B:w).G(0,d),Math.max(x.y,e),x.a)},
v1(d){return this.b2g(d,0)},
gfN(){var x=this.a.gj4()
return new B.I(x,x,x,x)},
N(d){var x,w=this,v=w.a.N(d),u=w.d.ba(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.ba(0,d)
return new A.pg(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
axa(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.LU
return new A.pg(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
bz(d){var x=null
return this.axa(x,x,x,d,x)},
l0(d){var x=null
return this.axa(d,x,x,x,x)},
b_4(d,e){return this.axa(d,e,null,null,null)},
lr(d,e){var x=A.a0R(d)
if(x!=null)return A.uRM(x,this,e)
return this.wW(d,e)},
lz(d,e){var x=A.a0R(d)
if(x!=null)return A.uRM(this,x,e)
return this.wX(d,e)},
bFD(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a5(a4),a1=d.x,a2=a1==null?null:a1.a5(a4)
if(a2==null)a2=C.B
x=a3.ao(-a5)
w=new A.jIq()
v=new A.jIo(new A.jIn(d,w),new A.jIp(d,Math.max(x.gaD()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.E
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gaOR()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.aXg(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.f2(4,d.gavo(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].xa(0,C.aD)
o=g[1].xa(0,C.aD)
f=g[2].xa(0,C.aD)
e=B.ta(x,g[3].xa(0,C.aD),f,a1,o).GM()
return new B.bo(x,B.a([new B.aq(e.e,e.f),new B.aq(e.r,e.w),new B.aq(e.x,e.y),new B.aq(e.z,e.Q)],y.K),m)},
abh(d,e,f){var x=this.bFD(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.ta(x.a,w[3],t,v,u)},
dkU(a5,a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a5.a,a1=a5.b,a2=a5.c,a3=a5.d,a4=B.a([new B.q(a0,a1),new B.q(a2,a1),new B.q(a2,a3),new B.q(a0,a3)],y.g)
a3=$.B()
a0=B.a([],y.v)
x=new B.ac(a3.r,C.P,d,d,a0)
for(a1=a7==null,a2=!a1,w=this.r,v=this.b,u=0;u<4;++u){a3=(u&1)===1
if(a3){t=a6[u]
s=t.a}else{t=a6[u]
s=t.b}r=a3?t.b:t.a
q=new A.jIl(a4,u,s,r)
p=q.$1(C.kD)
a3=p.a
t=p.b
if(u===0){a3=new B.ba(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bL(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}else{a3=new B.af(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bL(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}o=a1?d:a7[u]
if(o==null)o=w
if(o==null)n=v
else n=a2&&A.htP(o)==null?A.auV(o):d
if(n==null){o.toString
m=A.wmJ(o,s,r)}else m=A.vc3(n,s,r)
l=n===D.wq||n===D.acU||n===D.acV
for(a3=m.length,k=0;k<m.length;m.length===a3||(0,B.D)(m),++k){t=m[k].a
j=t[1]
i=t[2]
h=q.$1(t[3])
if(l){t=new B.af(h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bL(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null
continue}f=q.$1(j)
e=q.$1(i)
t=new B.ne(f.a,f.b,e.a,e.b,h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bL(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.M(new B.dv())
return x},
E6(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.gas_()){x=new B.ac($.B().r,C.P,null,null,B.a([],y.v))
x.M(new B.f5(p.abh(d,e,f)))
return x}x=$.vxb()
B.mr(p)
w=x.a.get(p)
if(w==null){w=B.ay(y.z,y.i)
x.a2(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bo(new B.F(v,t),e,f)
r=w.v(0,s)
if(r==null){if(w.gad(w)>=8)w.bV(0)
q=p.bFD(new B.x(0,0,0+v,0+t),e,f)
r=p.dkU(q.a,q.b,q.c)
w.a2(0,s,r)}return r.bN(new B.q(x,u))},
d6(d,e){return this.E6(d,e,0)},
jn(d){return this.d6(d,null)},
iv(d,e){return this.E6(d,e,this.a.gj4())},
o5(d){return this.iv(d,null)},
gu5(){return!0},
oy(d,e,f,g){if(this.gas_())d.bS(this.abh(e,g,0),f)
else d.a9(this.E6(e,g,0),f)},
zP(d,e,f){return this.oy(d,e,f,null)},
hr(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.bo)return
x=t.b
if(x===0){if(u.gas_())d.bS(u.abh(e,f,0),t.mQ())
else d.a9(u.E6(e,f,0),t.mQ())
return}if(u.gas_()){x=u.abh(e,f,-t.gAc())
w=u.abh(e,f,t.gj4())
$.B()
v=B.E()
v.r=t.a.gq()
d.xV(x,w,v)
return}d.a9(u.E6(e,f,-(x*t.d)/2),t.mQ())},
I(d,e){return this.hr(d,e,null)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.pg&&e.a.j(0,x.a)&&e.b===x.b&&J.L(e.c,x.c)&&e.d.j(0,x.d)&&e.f.j(0,x.f)&&e.e==x.e&&B.by(e.r,x.r)&&A.vS_(e.w,x.w)&&J.L(e.x,x.x)&&e.y===x.y},
gaa(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.dx(v)
x=w.w
if(x==null)x=null
else x=B.dx(new B.rC(x,new A.jIs(),B.aN(x).n("rC<1,ag?>")))
return B.aZ(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
W(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gC4())x="full"
else{w=u.d
x=t.length===0?w.W(0):w.W(0)+", full at "+C.d.ap(t,", ")}t=u.c
v=t==null||t.gb1(0)?"":" "+t.of()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.W(0)+")"}}
A.op.prototype={
h9(d){var x,w=this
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
bRq(d,e){var x,w,v,u=this,t=null,s=d===E.bH
if(s||d===E.bS)x=C.bF
else{x=u.h9(d)
x=B.hn(new B.aq(x,x))}w=s?D.brX:D.LU
v=s?u.r:t
return new A.pg(u.a,t,x,v,w,u.w,t,t,0,e)},
yC(d){return this.bRq(d,C.t)},
aYN(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.bS
x=d.b
if(x==null)x=E.bS
w=d.c
if(w==null)w=E.bS
v=d.d
if(v==null)v=E.bS
if(i===x&&x===w&&w===v)return k.bRq(i,e)
u=new A.jIt(k)
t=new A.jIu()
s=C.d.k(B.a([i,x,w,v],y.U),E.bH)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.pg(k.a,j,new H.kt(r,q,p,u),l,new B.bg([o,n,m,t]),k.w,j,j,0,e)},
tS(d){return this.aYN(d,C.t)},
vP(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.op(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
R6(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.op(v,u,t,s,r,q,x.r,w)},
bSC(d){var x=null
return this.R6(x,d,x,x,x,x)},
b__(d){var x=null
return this.R6(x,x,x,x,d,x)},
bSK(d){var x=null
return this.R6(x,x,x,d,x,x)},
bSH(d){var x=null
return this.R6(x,x,d,x,x,x)},
bSB(d){var x=null
return this.R6(d,x,x,x,x,x)},
bSQ(d){var x=null
return this.R6(x,x,x,x,x,d)},
axc(d,e,f,g,h){return this.R6(d,e,f,g,h,null)},
aez(d,e,f,g){return this.R6(null,d,e,f,g,null)},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.op&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.by(e.w,w.w)
else x=!0
return x},
gaa(d){var x=this,w=x.w
if(w==null)w=null
else w=B.dx(w)
return B.aZ(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.fCM.prototype={}
A.fCN.prototype={}
var z=a.updateTypes(["y(TL?)","aq(pf)","n(pf)"])
A.rwA.prototype={
$1(d){return new B.q(1-Math.sin(d),1-Math.cos(d))},
$S:184}
A.rwB.prototype={
$1(d){return new B.q(-Math.cos(d),Math.sin(d))},
$S:184}
A.rwC.prototype={
$1(d){return new B.q(Math.cos(d),Math.sin(d))},
$S:184}
A.rwD.prototype={
$1(d){return new B.q(-Math.sin(d),Math.cos(d))},
$S:184}
A.rwE.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cW(e*d)/e},
$S:14}
A.jIv.prototype={
$1(d){return d==null},
$S:z+0}
A.jIr.prototype={
$1(d){return d==null||d===D.d5},
$S:z+0}
A.jIm.prototype={
$1(d){return A.htP(d)==null},
$S:2075}
A.jIq.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cF(d),w=0,v=0;v<6;++v){u=D.a75[v]
t=x.v(d,u.a)
if(t!==0)w+=t*A.wi_(u,e,f)}return w},
$S:926}
A.jIn.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:926}
A.jIp.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.fl(this.c.$3(d,x,e)),0))},
$S:2077}
A.jIo.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.aq(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.D(g,0,1)
if(g===0)return w
x=this.b
x=B.afV(w,new B.aq(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:2078}
A.jIl.prototype={
$1(d){var x=this,w=x.b
return x.a[w].aA(0,D.fc0[w].ba(0,d.a*x.c)).aA(0,D.eUt[w].ba(0,d.b*x.d))},
$S:348}
A.jIs.prototype={
$1(d){return d},
$S:602}
A.jIt.prototype={
$1(d){var x
if(d===E.bS||d===E.bH)x=C.aD
else{x=this.a.h9(d)
x=new B.aq(x,x)}return x},
$S:z+1}
A.jIu.prototype={
$1(d){return d===E.bH?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.TL,B.hu)
v(B.dp,[A.rwA,A.rwB,A.rwC,A.rwD,A.jIv,A.jIr,A.jIm,A.jIq,A.jIn,A.jIo,A.jIl,A.jIs,A.jIt,A.jIu])
v(B.e9,[A.rwE,A.jIp])
v(B.ag,[A.fCN,A.fCM])
w(A.em4,A.fCN)
w(A.pg,B.dI)
w(A.op,A.fCM)
x(A.fCM,B.bS)
x(A.fCN,B.bS)})()
B.cB(b.typeUniverse,JSON.parse('{"TL":{"aw":[]},"pg":{"dI":[],"hg":[]}}'))
var y=(function rtii(){var x=B.Q
return{_:x("vL"),b:x("o<X<n>>"),g:x("o<q>"),v:x("o<f7>"),K:x("o<aq>"),U:x("o<pf>"),e:x("o<+(q,q,q,q)>"),s:x("o<j>"),n:x("o<n>"),m:x("o<TL?>"),H:x("X<n>"),i:x("j9"),z:x("+(F,oP?,n)"),S:x("+(q,q,q,q)"),Q:x("v_")}})();(function constants(){var x=a.makeConstList
D.wq=new A.TL(2,"bevel")
D.d5=new A.TL(0,"round")
D.LU=new B.bg([0,0,0,0])
D.eUt=x([C.kD,C.e6,F.Qt,F.rm],y.g)
D.rr=new A.TL(1,"continuous")
D.acU=new A.TL(3,"notch")
D.acV=new A.TL(4,"step")
D.awr=new A.TL(5,"concave")
D.a75=x([D.d5,D.rr,D.wq,D.acU,D.acV,D.awr],B.Q("o<TL>"))
D.fBb=new B.q(0.72,0)
D.fBY=new B.q(0.44,0)
D.bj4=new B.q(0.22,0.22)
D.hci=new B.bg([C.kD,D.fBb,D.fBY,D.bj4])
D.fzt=new B.q(0,0.44)
D.fA0=new B.q(0,0.72)
D.hcj=new B.bg([D.bj4,D.fzt,D.fA0,C.e6])
D.f1D=x([D.hci,D.hcj],y.e)
D.fc0=x([C.e6,F.Qt,F.rm,C.kD],y.g)
D.y_=new A.op(D.d5,4,8,12,16,28,null,null)
D.brX=new B.bg([1,1,1,1])
D.hcz=new B.bg([C.L,C.L,C.L,C.L])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"wTe","vxb",()=>B.pV("RawCornerBorder paths"))})()};
(a=>{a["x5kX65RoJHTGYukZJSZGr2G2XuI="]=a.current})($__dart_deferred_initializers__);