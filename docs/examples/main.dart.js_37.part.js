((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={Me:function Me(d,e){this.a=d
this.$ti=e},bYE:function bYE(d){this.a=d
this.b=null},
ksP(d,e,f){var x
A:{if(D.hq===d||D.Be===d){x=e-f
break A}if(D.os===d){x=e-0.5857864376269049*f
break A}if(D.a0W===d||D.a0X===d){x=e
break A}if(D.a0Y===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
jw6(d,e){var x,w=B.mb(d,e,0.3333333333333333)
w.toString
x=B.mb(d,e,0.6666666666666666)
x.toString
return new B.dV([d,w,x,e])},
jS2(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.dV([v,new B.t(s+t*m,u+w*m),new B.t(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
jSC(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.jS2(new A.iIP(),new A.iIQ(),2)
case 5:return A.jS2(new A.iIR(),new A.iIS(),2)
case 1:return D.cZq
case 2:return B.a([A.jw6(C.ks,C.cW)],y.e)
case 3:return B.a([A.jw6(C.ks,F.x1),A.jw6(F.x1,C.cW)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.cL(x)))
v=new A.iIT()
u=B.a([C.ks],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.t(v.$2(1-(t-1)/x,e),r))
u.push(new B.t(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.mb(s,p,0.3333333333333333)
o.toString
n=B.mb(s,p,0.6666666666666666)
n.toString
x.push(new B.dV([s,o,n,p]))}return x}},
kxd(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aF(d,y.S)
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
C.e.kG(f,w)
C.e.UB(f,w,B.a([new B.dV([p,new B.t(r,l),new B.t(i,h),g]),new B.dV([g,new B.t(t,s),new B.t(k,j),m])],x))}return f},
kw0(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=B.e9(8,D.dwY,!1,y.S)
for(x=y.e,w=0;w<6;++w){v=D.LC[w]
u=d[v.a]
if(u===0)continue
t=A.kxd(A.jSC(v,e,f))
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
s.push(new B.dV([new B.t(p.a+n.a*u,p.b+n.b*u),new B.t(m.a+l.a*u,m.b+l.b*u),new B.t(k.a+j.a*u,k.b+j.b*u),new B.t(q.a+o.a*u,q.b+o.b*u)]))}i=s}return i},
jwf(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.LC[x]===d?1:0)
return w},
jUf(d,e,f){var x,w,v=B.a([],y.n)
for(x=0;x<d.length;++x){w=d[x]
v.push(w+(e[x]-w)*f)}return v},
jvG(d){var x,w,v
for(x=d.length,w=0,v=1;v<x;++v)if(d[v]>d[w])w=v
return D.LC[w]},
jUs(d){var x,w,v,u=A.jvG(d).a
for(x=d.length,w=0;w<x;++w){v=d[w]
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
adb(d,e,f,g){return new A.ow(g,d,null,e?D.aEg:D.Fp,null,null,0,f)},
jKs(d){var x,w,v
A:{if(d instanceof A.ow){x=d
break A}if(d instanceof B.ce){w=d.a
v=d.b
x=A.adb(v,!1,w,D.hq)
break A}if(d instanceof G.rf){w=d.a
v=d.b
x=A.adb(v,!1,w,D.Be)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.adb(v,!1,w,D.os)
break A}if(d instanceof B.kS){w=d.a
x=A.adb(C.bH,!0,w,D.hq)
break A}x=null
break A}return x},
jKt(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.jUf(d.gakO(),e.gakO(),f)
w=B.eu(d.a,e.a,f)
v=A.jvG(x)
u=B.q5(d.c,e.c,f)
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
if(l!=null&&e.d!=null)l=B.bu(l,e.d,f)
else l=f<0.5?l:e.d
k=A.jUs(x)
j=B.lh(d.r,e.r,f)
i=B.bu(d.w,e.w,f)
i.toString
return new A.ow(v,u,l,new B.dV([s+(q-s)*f,p+(o-p)*f,n+(m-n)*f,t+(r-t)*f]),k,j,i,w)},
jwe(d){return isFinite(d)&&d===C.i.cf(d)?""+C.i.af(d):B.at(d)},
zQ:function zQ(d,e){this.a=d
this.b=e},
iIP:function iIP(){},
iIQ:function iIQ(){},
iIR:function iIR(){},
iIS:function iIS(){},
iIT:function iIT(){},
ow:function ow(d,e,f,g,h,i,j,k){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.a=k},
e8y:function e8y(d){this.a=d},
e8v:function e8v(d,e){this.a=d
this.b=e},
e8x:function e8x(d,e,f){this.a=d
this.b=e
this.c=f},
e8w:function e8w(d,e){this.a=d
this.b=e},
e8u:function e8u(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iK:function iK(d,e){this.a=d
this.b=e},
e2:function e2(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
qt:function qt(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
e8z:function e8z(d){this.a=d},
e8A:function e8A(){},
ox:function ox(d,e,f){this.a=d
this.b=e
this.c=f},
i_:function i_(d,e){this.a=d
this.b=e},
bZx:function bZx(d,e){this.a=d
this.b=e},
tF:function tF(d,e,f,g,h,i,j,k,l,m,n){var _=this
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
e9w:function e9w(d,e){this.a=d
this.b=e},
cGM:function cGM(){},
cGN:function cGN(){},
cH0:function cH0(){},
cH1:function cH1(){}},D,F,G,E,H
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[247],A)
D=c[473]
F=c[727]
G=c[296]
E=c[309]
H=c[269]
A.Me.prototype={
gacT(){var x,w,v,u
for(x=this.a,w=x.length,v=0;v<w;++v){u=x[v]
if(u!=null)return u}return null},
gbb(d){return this.gacT()==null},
ghD(d){return this.gacT()!=null},
gag(d){var x=this.gacT()
return x==null?B.O(B.a7()):x},
gb3(d){var x=this.a
return new A.bYE(new J.lP(x,x.length,B.aE(x).k("lP<1>")))}}
A.bYE.prototype={
B(){var x,w,v
this.b=null
for(x=this.a,w=x.$ti.c;x.B();){v=x.d
if(v==null)v=w.a(v)
if(v!=null){this.b=v
return!0}}return!1},
gK(){var x=this.b
return x==null?B.O(B.a7()):x}}
A.zQ.prototype={
a1(){return"RawCornerStyle."+this.b}}
A.ow.prototype={
gUl(){var x=this.e.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gakO(){var x=this.f
return x==null?A.jwf(this.b):x},
I4(d){var x=this,w=x.r
return new A.ow(x.b,x.c,x.d,x.e,x.f,(w==null?C.G:w).I(0,d),Math.max(x.w,0),x.a)},
gel(){var x=this.a.gfC()
return new B.L(x,x,x,x)},
a6(d){var x,w=this,v=w.a.a6(d),u=w.c.bl(0,d),t=w.d
t=t==null?null:t*d
x=w.r
if(x==null)x=null
else x=x.bl(0,d)
return new A.ow(w.b,u,t,w.e,w.f,x,w.w*d,v)},
bp(d){var x=this,w=d==null?x.a:d
return new A.ow(x.b,x.c,x.d,x.e,x.f,x.r,x.w,w)},
iB(d,e){var x=A.jKs(d)
if(x!=null)return A.jKt(x,this,e)
return this.qF(d,e)},
iC(d,e){var x=A.jKs(d)
if(x!=null)return A.jKt(this,x,e)
return this.q_(d,e)},
aMo(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=j.c.P(e),h=j.r,g=h==null?null:h.P(e)
if(g==null)g=C.G
x=d.bf(-f)
h=new A.e8y(j.gakO())
h=new A.e8w(new A.e8v(j,h),new A.e8x(j,Math.max(x.gct()/2,0),h))
w=j.e.a
v=w[0]
u=w[1]
t=w[2]
s=w[3]
w=y.n
r=e===C.E?B.a([u,v,t,s],w):B.a([v,u,s,t],w)
q=g.a+f
p=g.c+f
o=g.b+f
n=g.d+f
m=[h.$4(i.a,q,o,r[0]),h.$4(i.b,p,o,r[1]),h.$4(i.d,p,n,r[2]),h.$4(i.c,q,n,r[3])]
h=m[0].os(0,C.ag)
w=m[1].os(0,C.ag)
l=m[2].os(0,C.ag)
k=B.pl(x,m[3].os(0,C.ag),l,h,w).EV()
return new B.w(x,B.a([new B.aH(k.e,k.f),new B.aH(k.r,k.w),new B.aH(k.x,k.y),new B.aH(k.z,k.Q)],y.K))},
Rl(d,e,f){var x=this.aMo(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.pl(x.a,w[3],t,v,u)},
bMN(a1,a2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=a1.a,f=a1.b,e=a1.c,d=a1.d,a0=B.a([new B.t(g,f),new B.t(e,f),new B.t(e,d),new B.t(g,d)],y.g)
d=$.H()
g=B.a([],y.v)
x=new B.aL(d.r,C.Y,null,null,g)
for(w=this.f,f=this.b,e=w==null,v=0;v<4;++v){d=(v&1)===1
if(d){u=a2[v]
t=u.a}else{u=a2[v]
t=u.b}s=d?u.b:u.a
r=new A.e8u(a0,v,t,s)
q=r.$1(C.ks)
d=q.a
u=q.b
if(v===0){d=new B.bL(d,u)
g.push(d)
u=x.f
if(u!=null)d.cg(u)
d=x.e
if(d!=null)d.a.delete()
x.e=null}else{d=new B.aK(d,u)
g.push(d)
u=x.f
if(u!=null)d.cg(u)
d=x.e
if(d!=null)d.a.delete()
x.e=null}p=e?A.jSC(f,t,s):A.kw0(w,t,s)
for(d=p.length,o=0;o<p.length;p.length===d||(0,B.F)(p),++o){u=p[o].a
n=u[1]
m=u[2]
l=u[3]
k=r.$1(n)
j=r.$1(m)
i=r.$1(l)
u=new B.rx(k.a,k.b,j.a,j.b,i.a,i.b)
g.push(u)
h=x.f
if(h!=null)u.cg(h)
u=x.e
if(u!=null)u.a.delete()
x.e=null}}x.O(new B.ee())
return x},
tj(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.f==null&&p.b===D.hq){x=new B.aL($.H().r,C.Y,null,null,B.a([],y.v))
x.O(new B.f7(p.Rl(d,e,f)))
return x}x=$.k23()
B.iD(p)
w=x.a.get(p)
if(w==null){w=B.av(y.z,y.i)
x.W(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bO(new B.K(v,t),e,f)
r=w.t(0,s)
if(r==null){if(w.gab(w)>=8)w.bw(0)
q=p.aMo(new B.D(0,0,0+v,0+t),e,f)
r=p.bMN(q.a,q.b)
w.W(0,s,r)}return r.cw(new B.t(x,u))},
dw(d,e){return this.tj(d,e,0)},
hq(d){return this.dw(d,null)},
hK(d,e){return this.tj(d,e,this.a.gfC())},
ol(d){return this.hK(d,null)},
gnD(){return!0},
ln(d,e,f,g){var x=this
if(x.f==null&&x.b===D.hq)d.c8(x.Rl(e,g,0),f)
else d.ap(x.tj(e,g,0),f)},
tT(d,e,f){return this.ln(d,e,f,null)},
hb(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.d3)return
x=t.b
if(x===0){if(u.f==null&&u.b===D.hq)d.c8(u.Rl(e,f,0),t.js())
else d.ap(u.tj(e,f,0),t.js())
return}if(u.f==null&&u.b===D.hq){x=u.Rl(e,f,-t.gqE())
w=u.Rl(e,f,t.gfC())
$.H()
v=B.I()
v.r=t.a.gq()
d.tD(x,w,v)
return}d.ap(u.tj(e,f,-(x*t.d)/2),t.js())},
M(d,e){return this.hb(d,e,null)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.ow&&e.a.i(0,x.a)&&e.b===x.b&&e.c.i(0,x.c)&&e.e.i(0,x.e)&&e.d==x.d&&B.bM(e.f,x.f)&&J.E(e.r,x.r)&&e.w===x.w},
ga2(d){var x=this,w=x.f
if(w==null)w=null
else w=B.cH(w)
return B.aS(x.a,x.b,x.c,x.e,x.d,w,x.r,x.w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
D(d){var x,w,v=this,u=v.e.a,t=u[0],s=u[1],r=u[2],q=u[3]
u=B.a([],y.s)
if(t>=1)u.push("topStart")
if(s>=1)u.push("topEnd")
if(r>=1)u.push("bottomStart")
if(q>=1)u.push("bottomEnd")
if(v.gUl())x="full"
else{w=v.c
x=u.length===0?w.D(0):w.D(0)+", full at "+C.e.aL(u,", ")}return"RawCornerBorder("+v.b.b+", "+x+", "+v.a.D(0)+")"}}
A.iK.prototype={
a1(){return"RawCorner."+this.b}}
A.e2.prototype={
gaMn(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.d)},
gbb(d){var x=this
return x.a==null&&x.b==null&&x.c==null&&x.d==null},
aqj(d){var x,w,v,u=this,t=u.a
if(t==null)t=d.a
x=u.b
if(x==null)x=d.b
w=u.c
if(w==null)w=d.c
v=u.d
return new A.e2(t,x,w,v==null?d.d:v)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.e2&&e.a==w.a&&e.b==w.b&&e.c==w.c&&e.d==w.d
else x=!0
return x},
ga2(d){var x=this
return B.aS(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
kV(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.w("topStart",t.a),new B.w("topEnd",t.b),new B.w("bottomStart",t.c),new B.w("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCorners("+C.e.aL(s,", ")+")"},
D(d){return this.kV()}}
A.qt.prototype={
pO(d){var x,w=this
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
aSq(d,e){var x,w,v,u=this,t=d===D.bR
if(t||d===D.e5)x=C.bH
else{x=u.pO(d)
x=B.er(new B.aH(x,x))}w=t?D.aEg:D.Fp
v=t?u.r:null
return new A.ow(u.a,x,v,w,u.w,null,0,e)},
SR(d){return this.aSq(d,C.o)},
jx(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=d.a
if(j==null)j=D.e5
x=d.b
if(x==null)x=D.e5
w=d.c
if(w==null)w=D.e5
v=d.d
if(v==null)v=D.e5
if(j===x&&x===w&&w===v)return k.aSq(j,e)
u=new A.e8z(k)
t=new A.e8A()
s=C.e.m(B.a([j,x,w,v],y.U),D.bR)
r=u.$1(j)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(j)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:null
return new A.ow(k.a,new H.jz(r,q,p,u),l,new B.dV([o,n,m,t]),k.w,null,0,e)},
wV(d){return this.jx(d,C.o)},
LR(d,e,f,g,h){var x=this,w=e==null?x.b:e,v=h==null?x.c:h,u=g==null?x.d:g,t=f==null?x.e:f,s=d==null?x.f:d
return new A.qt(x.a,w,v,u,t,s,x.r,x.w)},
aTo(d){var x=null
return this.LR(x,d,x,x,x)},
aTx(d){var x=null
return this.LR(x,x,x,x,d)},
aTu(d){var x=null
return this.LR(x,x,x,d,x)},
aTs(d){var x=null
return this.LR(x,x,d,x,x)},
aTn(d){var x=null
return this.LR(d,x,x,x,x)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.qt&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bM(e.w,w.w)
else x=!0
return x},
ga2(d){var x=this,w=x.w
if(w==null)w=null
else w=B.cH(w)
return B.aS(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.ox.prototype={
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.ox&&e.a.i(0,w.a)&&e.b==w.b&&e.c==w.c
else x=!0
return x},
ga2(d){return B.aS(this.a,this.b,this.c,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.i_.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.i_&&e.a===this.a&&e.b===this.b},
ga2(d){return B.aS(this.a,this.b,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
D(d){var x=this.a,w=this.b
return x===w?"RawBand.fixed("+A.jwe(x)+")":"RawBand("+A.jwe(x)+", "+A.jwe(w)+")"}}
A.bZx.prototype={
a1(){return"RawCornerFreedom."+this.b}}
A.tF.prototype={
c5K(d){var x,w,v,u,t,s,r,q,p=this.z
if(p==null||p.m(0,d))return d
for(x=p.gb3(p),w=d.a,v=null;x.B();){u=x.gK()
if(v==null){v=u
continue}t=u.a
s=Math.abs(t-w)
r=v.a
q=Math.abs(r-w)
if(s>=q)t=s===q&&t>r
else t=!0
if(t)v=u}v.toString
return v},
hT(d,e,f){return this.bjy(d,e).a},
bjy(d,e){var x,w,v,u,t
if(d==null||d.gbb(0))return new B.w(e,D.a_y)
x=B.a([],y.L)
w=new A.e9w(this,x)
switch(this.y.a){case 0:if(d.aqj(e).i(0,e))return new B.w(e,D.a_y)
return new B.w(e,D.cX2)
case 1:v=d.aqj(e)
u=y.o
if(B.bx(new A.Me(v.gaMn(),u),u.k("aR.E")).a>1)return new B.w(e,D.d2o)
t=B.hJ(new A.Me(v.gaMn(),u))
if(t==null||v.i(0,e))return new B.w(e,D.a_y)
w=w.$1(t)
w.toString
return new B.w(new A.e2(w,w,w,w),x)
case 2:return new B.w(new A.e2(w.$1(d.a),w.$1(d.b),w.$1(d.c),w.$1(d.d)).aqj(e),x)}},
c5L(d){var x,w,v,u,t=this.a
if(t.m(0,d))return d
for(x=0;x<3;++x){w=D.d2Q[x]
if(!C.e.m(w,d))continue
for(v=C.e.gb3(w);v.B();){u=v.gK()
if(t.m(0,u))return u}}return t.gag(0)},
uD(d,e,f){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=p.c5L(o.a),m=p.b
m=C.i.G(Math.max(o.b,0),m.a,m.b)
x=p.c
x=C.i.G(Math.max(o.c,0),x.a,x.b)
w=p.d
w=C.i.G(Math.max(o.d,0),w.a,w.b)
v=p.e
v=C.i.G(Math.max(o.e,0),v.a,v.b)
u=p.f
u=C.i.G(Math.max(o.f,0),u.a,u.b)
t=o.r
if(!(t==null||p.r==null)){s=p.r
s=C.i.G(t,s.a,s.b)
t=s}s=p.w
if(s==null||e.b==null)s=null
else{r=e.b
r.toString
s=C.i.G(Math.max(r,0),s.a,s.b)}r=p.x
if(r==null||e.c==null)r=null
else{q=e.c
q.toString
r=C.i.G(Math.max(q,0),r.a,r.b)}return new A.ox(new A.qt(n,m,x,w,v,u,t,null),s,r)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.tF&&B.oI(e.a,w.a)&&e.b.i(0,w.b)&&e.c.i(0,w.c)&&e.d.i(0,w.d)&&e.e.i(0,w.e)&&e.f.i(0,w.f)&&J.E(e.r,w.r)&&J.E(e.w,w.w)&&J.E(e.x,w.x)&&e.y===w.y&&B.oI(e.z,w.z)
else x=!0
return x},
ga2(d){var x=this,w=B.bYI(x.a),v=x.z
v=v==null?null:B.bYI(v)
return B.aS(w,x.b,x.c,x.d,x.e,x.f,x.r,x.w,x.x,x.y,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.cGM.prototype={}
A.cGN.prototype={}
A.cH0.prototype={}
A.cH1.prototype={}
var z=a.updateTypes(["aH(iK)","q(iK)","iK?(iK?)"])
A.iIP.prototype={
$1(d){return new B.t(1-Math.sin(d),1-Math.cos(d))},
$S:231}
A.iIQ.prototype={
$1(d){return new B.t(-Math.cos(d),Math.sin(d))},
$S:231}
A.iIR.prototype={
$1(d){return new B.t(Math.cos(d),Math.sin(d))},
$S:231}
A.iIS.prototype={
$1(d){return new B.t(-Math.sin(d),Math.cos(d))},
$S:231}
A.iIT.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cf(e*d)/e},
$S:13}
A.e8y.prototype={
$2(d,e){var x,w,v,u,t
for(x=this.a,w=0,v=0;v<6;++v){u=D.LC[v]
t=x[u.a]
if(t!==0)w+=t*A.ksP(u,d,e)}return w},
$S:13}
A.e8v.prototype={
$2(d,e){if(d<=0)return 0
return Math.max(Math.max(this.b.$2(d,e),Math.min(d,this.a.w)),0)},
$S:13}
A.e8x.prototype={
$1(d){var x=this.a.d,w=this.b
return x==null?w:Math.min(w,Math.max(B.eU(this.c.$2(x,d)),0))},
$S:5}
A.e8w.prototype={
$4(d,e,f,g){var x=this.a,w=new B.aH(x.$2(d.a,e),x.$2(d.b,f))
g=C.i.G(g,0,1)
if(g===0)return w
x=this.b
x=B.Ms(w,new B.aH(x.$1(e),x.$1(f)),g)
x.toString
return x},
$S:840}
A.e8u.prototype={
$1(d){var x=this,w=x.b
return x.a[w].aG(0,D.d4_[w].bl(0,d.a*x.c)).aG(0,D.cUW[w].bl(0,d.b*x.d))},
$S:254}
A.e8z.prototype={
$1(d){var x
if(d===D.e5||d===D.bR)x=C.ag
else{x=this.a.pO(d)
x=new B.aH(x,x)}return x},
$S:z+0}
A.e8A.prototype={
$1(d){return d===D.bR?1:0},
$S:z+1}
A.e9w.prototype={
$1(d){var x,w
if(d==null)return null
x=this.a.c5K(d)
if(x!==d){w=d.b
this.b.push(new B.w("corner "+w,"holds corner "+w+" to "+x.b+", the nearest step it allows"))}return x},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.Me,B.aR)
v(B.a0,[A.bYE,A.cGN,A.cGM,A.cH1,A.i_,A.cH0])
v(B.ez,[A.zQ,A.iK,A.bZx])
v(B.ck,[A.iIP,A.iIQ,A.iIR,A.iIS,A.e8x,A.e8w,A.e8u,A.e8z,A.e8A,A.e9w])
v(B.d8,[A.iIT,A.e8y,A.e8v])
w(A.ow,B.cw)
w(A.e2,A.cGN)
w(A.qt,A.cGM)
w(A.ox,A.cH1)
w(A.tF,A.cH0)
x(A.cGM,B.by)
x(A.cGN,B.by)
x(A.cH0,B.by)
x(A.cH1,B.by)})()
B.bP(b.typeUniverse,JSON.parse('{"Me":{"aR":["1"],"aR.E":"1"},"ow":{"cw":[],"dX":[]}}'))
B.jh(b.typeUniverse,JSON.parse('{"bYE":1}'))
var y=(function rtii(){var x=B.G
return{_:x("tf"),g:x("p<t>"),v:x("p<ea>"),K:x("p<aH>"),U:x("p<iK>"),F:x("p<zQ>"),L:x("p<+(n,n)>"),e:x("p<+(t,t,t,t)>"),s:x("p<n>"),n:x("p<q>"),d:x("p<iK?>"),o:x("Me<iK>"),i:x("nc"),z:x("+(K,mj?,q)"),S:x("+(t,t,t,t)")}})();(function constants(){var x=a.makeConstList
D.cUW=x([C.ks,C.cW,E.PQ,E.oq],y.g)
D.hq=new A.zQ(0,"round")
D.Be=new A.zQ(1,"continuous")
D.os=new A.zQ(2,"bevel")
D.a0W=new A.zQ(3,"notch")
D.a0X=new A.zQ(4,"step")
D.a0Y=new A.zQ(5,"concave")
D.LC=x([D.hq,D.Be,D.os,D.a0W,D.a0X,D.a0Y],y.F)
D.dsP=new B.w("corners fixed","ignores a corners override: its corners are fixed")
D.cX2=x([D.dsP],y.L)
D.djz=new B.t(0.72,0)
D.djW=new B.t(0.44,0)
D.az6=new B.t(0.22,0.22)
D.dwS=new B.dV([C.ks,D.djz,D.djW,D.az6])
D.diO=new B.t(0,0.44)
D.dj4=new B.t(0,0.72)
D.dwT=new B.dV([D.az6,D.diO,D.dj4,C.cW])
D.cZq=x([D.dwS,D.dwT],y.e)
D.a_y=x([],y.L)
D.b2=new A.iK(1,"extraSmall")
D.af=new A.iK(2,"small")
D.ao=new A.iK(3,"medium")
D.c_=new A.iK(4,"large")
D.fy=new A.iK(5,"extraLarge")
D.dsN=new B.w("corners mixed","ignores a corners override whose corners differ: it takes one step on every corner")
D.d2o=x([D.dsN],y.L)
D.cYC=x([D.hq,D.Be],y.F)
D.cT7=x([D.os,D.a0W,D.a0X],y.F)
D.cYD=x([D.a0Y],y.F)
D.d2Q=x([D.cYC,D.cT7,D.cYD],B.G("p<T<zQ>>"))
D.d4_=x([C.cW,E.PQ,E.oq,C.ks],y.g)
D.Fp=new B.dV([0,0,0,0])
D.e5=new A.iK(0,"none")
D.bR=new A.iK(6,"full")
D.np=new A.bZx(2,"perCorner")
D.aDp=new A.bZx(1,"uniform")
D.aEg=new B.dV([1,1,1,1])
D.dwY=new B.dV([C.M,C.M,C.M,C.M])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"kJ1","k23",()=>B.kD("RawCornerBorder paths",B.G("eP<+(K,mj?,q),nc>")))})()};
(a=>{a["aXZZ8iOzxK03vw7AfbWMLqskjN0="]=a.current})($__dart_deferred_initializers__);