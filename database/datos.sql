--
-- PostgreSQL database dump
--

\restrict gIHhZRE7NSV4OWpT3ngaEmNONOU2cyGViTXw2oQdcaYjy8IjddigaZ4P8LSZipg

-- Dumped from database version 16.15 (Debian 16.15-1.pgdg13+2)
-- Dumped by pg_dump version 16.15 (Debian 16.15-1.pgdg13+2)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: libros_escenario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.libros_escenario (
    escenario text NOT NULL,
    book_id text NOT NULL,
    book_num integer,
    titulo text,
    categoria text,
    precio double precision,
    estrellas_tienda integer,
    obras_ol integer,
    ediciones_ol integer,
    votos_ol integer,
    rating_ol double precision,
    indicador double precision,
    estado text
);


--
-- Data for Name: libros_escenario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.libros_escenario (escenario, book_id, book_num, titulo, categoria, precio, estrellas_tienda, obras_ol, ediciones_ol, votos_ol, rating_ol, indicador, estado) FROM stdin;
base	the-secret-garden_413	413	The Secret Garden	Classics	15.08	4	12	1625	109	3.9541	2.6221	evaluable
base	the-metamorphosis_409	409	The Metamorphosis	Classics	28.58	1	3	6	5	3.2	1.1197	evaluable
base	the-pilgrims-progress_353	353	The Pilgrim's Progress	Classics	50.26	2	12	820	20	4.35	0.8655	evaluable
base	the-hound-of-the-baskervilles-sherlock-holmes-5_348	348	The Hound of the Baskervilles (Sherlock Holmes #5)	Classics	14.82	2	8	1920	63	4.0159	2.7098	evaluable
base	little-women-little-women-1_331	331	Little Women (Little Women #1)	Classics	28.07	4	8	1958	129	4.062	1.4471	evaluable
base	gone-with-the-wind_324	324	Gone with the Wind	Classics	32.49	3	4	370	53	3.7358	1.1498	evaluable
base	candide_316	316	Candide	Classics	58.63	3	6	1142	92	3.9783	0.6785	evaluable
base	animal-farm_313	313	Animal Farm	Classics	57.22	3	3	667	620	4.171	0.7289	evaluable
base	wuthering-heights_307	307	Wuthering Heights	Classics	17.73	3	7	2940	312	4.1026	2.3139	evaluable
base	the-picture-of-dorian-gray_270	270	The Picture of Dorian Gray	Classics	29.7	2	10	3044	141	4.1702	1.4041	evaluable
base	the-complete-stories-and-poems-the-works-of-edgar-allan-poe-cameo-edition_238	238	The Complete Stories and Poems (The Works of Edgar Allan Poe [Cameo Edition])	Classics	26.78	4	\N	\N	\N	\N	\N	sin_coincidencia
base	beowulf_126	126	Beowulf	Classics	38.35	2	17	134	78	3.7308	0.9728	evaluable
base	and-then-there-were-none_119	119	And Then There Were None	Classics	35.01	2	11	228	192	4.2188	1.205	evaluable
base	the-story-of-hong-gildong_84	84	The Story of Hong Gildong	Classics	43.19	4	1	1	0	\N	\N	sin_valoracion
base	the-little-prince_72	72	The Little Prince	Classics	45.42	2	9	9	3	4.3333	0.9541	evaluable
base	sense-and-sensibility_49	49	Sense and Sensibility	Classics	37.46	1	6	2112	66	4.0152	1.0719	evaluable
base	of-mice-and-men_37	37	Of Mice and Men	Classics	47.11	2	6	305	314	3.9936	0.8477	evaluable
base	emma_17	17	Emma	Classics	32.93	2	5	2287	72	3.9306	1.1936	evaluable
base	alice-in-wonderland-alices-adventures-in-wonderland-1_5	5	Alice in Wonderland (Alice's Adventures in Wonderland #1)	Classics	55.53	1	7	75	3	3.6667	0.6603	evaluable
base	sharp-objects_997	997	Sharp Objects	Mystery	47.82	4	3	37	36	3.8056	0.7958	evaluable
base	in-a-dark-dark-wood_963	963	In a Dark, Dark Wood	Mystery	19.63	1	15	32	19	3.4211	1.7428	evaluable
base	the-past-never-ends_942	942	The Past Never Ends	Mystery	56.5	4	1	2	0	\N	\N	sin_valoracion
base	a-murder-in-time_877	877	A Murder in Time	Mystery	16.64	1	1	5	2	5	3.0048	evaluable
base	the-murder-of-roger-ackroyd-hercule-poirot-4_852	852	The Murder of Roger Ackroyd (Hercule Poirot #4)	Mystery	44.1	4	7	228	86	4.2326	0.9598	evaluable
base	the-last-mile-amos-decker-2_754	754	The Last Mile (Amos Decker #2)	Mystery	54.21	2	13	36	8	4.25	0.784	evaluable
base	that-darkness-gardiner-and-renner-1_743	743	That Darkness (Gardiner and Renner #1)	Mystery	13.92	1	1	1	0	\N	\N	sin_valoracion
base	tastes-like-fear-di-marnie-rome-3_742	742	Tastes Like Fear (DI Marnie Rome #3)	Mystery	10.69	1	2	3	2	5	4.6773	evaluable
base	a-time-of-torment-charlie-parker-14_657	657	A Time of Torment (Charlie Parker #14)	Mystery	48.35	5	1	17	3	3.6667	0.7584	evaluable
base	a-study-in-scarlet-sherlock-holmes-1_656	656	A Study in Scarlet (Sherlock Holmes #1)	Mystery	16.73	2	9	1460	126	3.9921	2.3862	evaluable
base	poisonous-max-revere-novels-3_627	627	Poisonous (Max Revere Novels #3)	Mystery	26.8	3	\N	\N	\N	\N	\N	sin_coincidencia
base	murder-at-the-42nd-street-library-raymond-ambler-1_624	624	Murder at the 42nd Street Library (Raymond Ambler #1)	Mystery	54.36	4	2	3	0	\N	\N	sin_valoracion
base	most-wanted_623	623	Most Wanted	Mystery	35.28	3	3	6	3	3.6667	1.0393	evaluable
base	hide-away-eve-duncan-20_620	620	Hide Away (Eve Duncan #20)	Mystery	11.84	1	8	12	1	1	0.8446	evaluable
base	boar-island-anna-pigeon-19_613	613	Boar Island (Anna Pigeon #19)	Mystery	59.48	3	3	9	1	4	0.6725	evaluable
base	the-widow_609	609	The Widow	Mystery	27.26	2	1	17	5	3.2	1.1739	evaluable
base	playing-with-fire_602	602	Playing with Fire	Mystery	13.71	3	16	97	16	4.125	3.0088	evaluable
base	what-happened-on-beale-street-secrets-of-the-south-mysteries-2_506	506	What Happened on Beale Street (Secrets of the South Mysteries #2)	Mystery	25.37	5	3	3	1	4	1.5767	evaluable
base	the-bachelor-girls-guide-to-murder-herringford-and-watts-mysteries-1_491	491	The Bachelor Girl's Guide to Murder (Herringford and Watts Mysteries #1)	Mystery	52.3	5	1	1	0	\N	\N	sin_valoracion
base	delivering-the-truth-quaker-midwife-mystery-1_464	464	Delivering the Truth (Quaker Midwife Mystery #1)	Mystery	20.89	4	2	6	0	\N	\N	sin_valoracion
base	the-mysterious-affair-at-styles-hercule-poirot-1_452	452	The Mysterious Affair at Styles (Hercule Poirot #1)	Mystery	24.8	4	4	1094	93	4.0538	1.6346	evaluable
base	in-the-woods-dublin-murder-squad-1_433	433	In the Woods (Dublin Murder Squad #1)	Mystery	38.38	2	1	21	20	3.65	0.951	evaluable
base	the-silkworm-cormoran-strike-2_280	280	The Silkworm (Cormoran Strike #2)	Mystery	23.05	5	9	33	29	3.8966	1.6905	evaluable
base	the-exiled_247	247	The Exiled	Mystery	43.45	3	1	11	1	4	0.9206	evaluable
base	the-cuckoos-calling-cormoran-strike-1_239	239	The Cuckoo's Calling (Cormoran Strike #1)	Mystery	19.21	1	3	30	33	3.7879	1.9718	evaluable
base	extreme-prey-lucas-davenport-26_154	154	Extreme Prey (Lucas Davenport #26)	Mystery	25.4	3	2	9	4	4.25	1.6732	evaluable
base	career-of-evil-cormoran-strike-3_137	137	Career of Evil (Cormoran Strike #3)	Mystery	24.72	2	3	27	20	4.1	1.6586	evaluable
base	the-no-1-ladies-detective-agency-no-1-ladies-detective-agency-1_76	76	The No. 1 Ladies' Detective Agency (No. 1 Ladies' Detective Agency #1)	Mystery	57.7	4	4	59	24	3.5	0.6066	evaluable
base	the-girl-you-lost_66	66	The Girl You Lost	Mystery	12.29	5	1	1	0	\N	\N	sin_valoracion
base	the-girl-in-the-ice-dci-erika-foster-1_65	65	The Girl In The Ice (DCI Erika Foster #1)	Mystery	15.85	3	4	10	3	3	1.8927	evaluable
base	blood-defense-samantha-brinkman-1_8	8	Blood Defense (Samantha Brinkman #1)	Mystery	20.3	3	1	3	0	\N	\N	sin_valoracion
base	1st-to-die-womens-murder-club-1_2	2	1st to Die (Women's Murder Club #1)	Mystery	53.98	1	2	68	31	4.0968	0.7589	evaluable
base	its-only-the-himalayas_981	981	It's Only the Himalayas	Travel	45.17	2	1	1	0	\N	\N	sin_valoracion
base	full-moon-over-noahs-ark-an-odyssey-to-mount-ararat-and-beyond_811	811	Full Moon over Noah’s Ark: An Odyssey to Mount Ararat and Beyond	Travel	49.43	4	2	6	0	\N	\N	sin_valoracion
base	see-america-a-celebration-of-our-national-parks-treasured-sites_732	732	See America: A Celebration of Our National Parks & Treasured Sites	Travel	48.87	3	\N	\N	\N	\N	\N	sin_coincidencia
base	vagabonding-an-uncommon-guide-to-the-art-of-long-term-world-travel_552	552	Vagabonding: An Uncommon Guide to the Art of Long-Term World Travel	Travel	36.94	2	1	3	11	3.7273	1.009	evaluable
base	under-the-tuscan-sun_504	504	Under the Tuscan Sun	Travel	37.33	3	10	22	3	4	1.0715	evaluable
base	a-summer-in-europe_458	458	A Summer In Europe	Travel	44.34	2	2	4	1	5	1.1276	evaluable
base	the-great-railway-bazaar_446	446	The Great Railway Bazaar	Travel	30.54	1	3	37	4	3.75	1.2279	evaluable
base	a-year-in-provence-provence-1_421	421	A Year in Provence (Provence #1)	Travel	56.88	4	8	22	10	4.1	0.7208	evaluable
base	the-road-to-little-dribbling-adventures-of-an-american-in-britain-notes-from-a-small-island-2_277	277	The Road to Little Dribbling: Adventures of an American in Britain (Notes From a Small Island #2)	Travel	23.21	1	1	15	5	3.2	1.3787	evaluable
base	neither-here-nor-there-travels-in-europe_198	198	Neither Here nor There: Travels in Europe	Travel	38.95	3	17	55	13	3.9231	1.0072	evaluable
base	1000-places-to-see-before-you-die_1	1	1,000 Places to See Before You Die	Travel	26.08	5	6	12	3	4	1.5337	evaluable
cambio_decision	the-secret-garden_413	413	The Secret Garden	Classics	15.08	4	12	1625	109	3.9541	2.6221	evaluable
cambio_decision	the-metamorphosis_409	409	The Metamorphosis	Classics	28.58	1	3	6	5	3.2	1.1197	evaluable
cambio_decision	the-pilgrims-progress_353	353	The Pilgrim's Progress	Classics	50.26	2	12	820	20	4.35	0.8655	evaluable
cambio_decision	the-hound-of-the-baskervilles-sherlock-holmes-5_348	348	The Hound of the Baskervilles (Sherlock Holmes #5)	Classics	14.82	2	8	1920	63	4.0159	2.7098	evaluable
cambio_decision	little-women-little-women-1_331	331	Little Women (Little Women #1)	Classics	28.07	4	8	1958	129	4.062	1.4471	evaluable
cambio_decision	gone-with-the-wind_324	324	Gone with the Wind	Classics	32.49	3	4	370	53	3.7358	1.1498	evaluable
cambio_decision	candide_316	316	Candide	Classics	58.63	3	6	1142	92	3.9783	0.6785	evaluable
cambio_decision	animal-farm_313	313	Animal Farm	Classics	57.22	3	3	667	620	4.171	0.7289	evaluable
cambio_decision	wuthering-heights_307	307	Wuthering Heights	Classics	17.73	3	7	2940	312	4.1026	2.3139	evaluable
cambio_decision	the-picture-of-dorian-gray_270	270	The Picture of Dorian Gray	Classics	29.7	2	10	3044	141	4.1702	1.4041	evaluable
cambio_decision	the-complete-stories-and-poems-the-works-of-edgar-allan-poe-cameo-edition_238	238	The Complete Stories and Poems (The Works of Edgar Allan Poe [Cameo Edition])	Classics	26.78	4	\N	\N	\N	\N	\N	sin_coincidencia
cambio_decision	beowulf_126	126	Beowulf	Classics	38.35	2	17	134	78	3.7308	0.9728	evaluable
cambio_decision	and-then-there-were-none_119	119	And Then There Were None	Classics	34	2	11	228	192	4.2188	1.2408	evaluable
cambio_decision	the-story-of-hong-gildong_84	84	The Story of Hong Gildong	Classics	43.19	4	1	1	0	\N	\N	sin_valoracion
cambio_decision	the-little-prince_72	72	The Little Prince	Classics	45.42	2	9	9	3	4.3333	0.9541	evaluable
cambio_decision	sense-and-sensibility_49	49	Sense and Sensibility	Classics	37.46	1	6	2112	66	4.0152	1.0719	evaluable
cambio_decision	of-mice-and-men_37	37	Of Mice and Men	Classics	47.11	2	6	305	314	3.9936	0.8477	evaluable
cambio_decision	emma_17	17	Emma	Classics	32.93	2	5	2287	72	3.9306	1.1936	evaluable
cambio_decision	alice-in-wonderland-alices-adventures-in-wonderland-1_5	5	Alice in Wonderland (Alice's Adventures in Wonderland #1)	Classics	55.53	1	7	75	3	3.6667	0.6603	evaluable
cambio_decision	sharp-objects_997	997	Sharp Objects	Mystery	47.82	4	3	37	36	3.8056	0.7958	evaluable
cambio_decision	in-a-dark-dark-wood_963	963	In a Dark, Dark Wood	Mystery	19.63	1	15	32	19	3.4211	1.7428	evaluable
cambio_decision	the-past-never-ends_942	942	The Past Never Ends	Mystery	56.5	4	1	2	0	\N	\N	sin_valoracion
cambio_decision	a-murder-in-time_877	877	A Murder in Time	Mystery	16.64	1	1	5	2	5	3.0048	evaluable
cambio_decision	the-murder-of-roger-ackroyd-hercule-poirot-4_852	852	The Murder of Roger Ackroyd (Hercule Poirot #4)	Mystery	44.1	4	7	228	86	4.2326	0.9598	evaluable
cambio_decision	the-last-mile-amos-decker-2_754	754	The Last Mile (Amos Decker #2)	Mystery	54.21	2	13	36	8	4.25	0.784	evaluable
cambio_decision	that-darkness-gardiner-and-renner-1_743	743	That Darkness (Gardiner and Renner #1)	Mystery	13.92	1	1	1	0	\N	\N	sin_valoracion
cambio_decision	tastes-like-fear-di-marnie-rome-3_742	742	Tastes Like Fear (DI Marnie Rome #3)	Mystery	10.69	1	2	3	2	5	4.6773	evaluable
cambio_decision	a-time-of-torment-charlie-parker-14_657	657	A Time of Torment (Charlie Parker #14)	Mystery	48.35	5	1	17	3	3.6667	0.7584	evaluable
cambio_decision	a-study-in-scarlet-sherlock-holmes-1_656	656	A Study in Scarlet (Sherlock Holmes #1)	Mystery	16.73	2	9	1460	126	3.9921	2.3862	evaluable
cambio_decision	poisonous-max-revere-novels-3_627	627	Poisonous (Max Revere Novels #3)	Mystery	26.8	3	\N	\N	\N	\N	\N	sin_coincidencia
cambio_decision	murder-at-the-42nd-street-library-raymond-ambler-1_624	624	Murder at the 42nd Street Library (Raymond Ambler #1)	Mystery	54.36	4	2	3	0	\N	\N	sin_valoracion
cambio_decision	most-wanted_623	623	Most Wanted	Mystery	35.28	3	3	6	3	3.6667	1.0393	evaluable
cambio_decision	hide-away-eve-duncan-20_620	620	Hide Away (Eve Duncan #20)	Mystery	11.84	1	8	12	1	1	0.8446	evaluable
cambio_decision	boar-island-anna-pigeon-19_613	613	Boar Island (Anna Pigeon #19)	Mystery	59.48	3	3	9	1	4	0.6725	evaluable
cambio_decision	the-widow_609	609	The Widow	Mystery	27.26	2	1	17	5	3.2	1.1739	evaluable
cambio_decision	playing-with-fire_602	602	Playing with Fire	Mystery	13.71	3	16	97	16	4.125	3.0088	evaluable
cambio_decision	what-happened-on-beale-street-secrets-of-the-south-mysteries-2_506	506	What Happened on Beale Street (Secrets of the South Mysteries #2)	Mystery	25.37	5	3	3	1	4	1.5767	evaluable
cambio_decision	the-bachelor-girls-guide-to-murder-herringford-and-watts-mysteries-1_491	491	The Bachelor Girl's Guide to Murder (Herringford and Watts Mysteries #1)	Mystery	52.3	5	1	1	0	\N	\N	sin_valoracion
cambio_decision	delivering-the-truth-quaker-midwife-mystery-1_464	464	Delivering the Truth (Quaker Midwife Mystery #1)	Mystery	20.89	4	2	6	0	\N	\N	sin_valoracion
cambio_decision	the-mysterious-affair-at-styles-hercule-poirot-1_452	452	The Mysterious Affair at Styles (Hercule Poirot #1)	Mystery	24.8	4	4	1094	93	4.0538	1.6346	evaluable
cambio_decision	in-the-woods-dublin-murder-squad-1_433	433	In the Woods (Dublin Murder Squad #1)	Mystery	38.38	2	1	21	20	3.65	0.951	evaluable
cambio_decision	the-silkworm-cormoran-strike-2_280	280	The Silkworm (Cormoran Strike #2)	Mystery	23.05	5	9	33	29	3.8966	1.6905	evaluable
cambio_decision	the-exiled_247	247	The Exiled	Mystery	43.45	3	1	11	1	4	0.9206	evaluable
cambio_decision	the-cuckoos-calling-cormoran-strike-1_239	239	The Cuckoo's Calling (Cormoran Strike #1)	Mystery	19.21	1	3	30	33	3.7879	1.9718	evaluable
cambio_decision	extreme-prey-lucas-davenport-26_154	154	Extreme Prey (Lucas Davenport #26)	Mystery	25.4	3	2	9	4	4.25	1.6732	evaluable
cambio_decision	career-of-evil-cormoran-strike-3_137	137	Career of Evil (Cormoran Strike #3)	Mystery	24.72	2	3	27	20	4.1	1.6586	evaluable
cambio_decision	the-no-1-ladies-detective-agency-no-1-ladies-detective-agency-1_76	76	The No. 1 Ladies' Detective Agency (No. 1 Ladies' Detective Agency #1)	Mystery	57.7	4	4	59	24	3.5	0.6066	evaluable
cambio_decision	the-girl-you-lost_66	66	The Girl You Lost	Mystery	12.29	5	1	1	0	\N	\N	sin_valoracion
cambio_decision	the-girl-in-the-ice-dci-erika-foster-1_65	65	The Girl In The Ice (DCI Erika Foster #1)	Mystery	15.85	3	4	10	3	3	1.8927	evaluable
cambio_decision	blood-defense-samantha-brinkman-1_8	8	Blood Defense (Samantha Brinkman #1)	Mystery	20.3	3	1	3	0	\N	\N	sin_valoracion
cambio_decision	1st-to-die-womens-murder-club-1_2	2	1st to Die (Women's Murder Club #1)	Mystery	53.98	1	2	68	31	4.0968	0.7589	evaluable
cambio_decision	its-only-the-himalayas_981	981	It's Only the Himalayas	Travel	45.17	2	1	1	0	\N	\N	sin_valoracion
cambio_decision	full-moon-over-noahs-ark-an-odyssey-to-mount-ararat-and-beyond_811	811	Full Moon over Noah’s Ark: An Odyssey to Mount Ararat and Beyond	Travel	49.43	4	2	6	0	\N	\N	sin_valoracion
cambio_decision	see-america-a-celebration-of-our-national-parks-treasured-sites_732	732	See America: A Celebration of Our National Parks & Treasured Sites	Travel	48.87	3	\N	\N	\N	\N	\N	sin_coincidencia
cambio_decision	vagabonding-an-uncommon-guide-to-the-art-of-long-term-world-travel_552	552	Vagabonding: An Uncommon Guide to the Art of Long-Term World Travel	Travel	36.94	2	1	3	11	3.7273	1.009	evaluable
cambio_decision	under-the-tuscan-sun_504	504	Under the Tuscan Sun	Travel	37.33	3	10	22	3	4	1.0715	evaluable
cambio_decision	a-summer-in-europe_458	458	A Summer In Europe	Travel	44.34	2	2	4	1	5	1.1276	evaluable
cambio_decision	the-great-railway-bazaar_446	446	The Great Railway Bazaar	Travel	30.54	1	3	37	4	3.75	1.2279	evaluable
cambio_decision	a-year-in-provence-provence-1_421	421	A Year in Provence (Provence #1)	Travel	56.88	4	8	22	10	4.1	0.7208	evaluable
cambio_decision	the-road-to-little-dribbling-adventures-of-an-american-in-britain-notes-from-a-small-island-2_277	277	The Road to Little Dribbling: Adventures of an American in Britain (Notes From a Small Island #2)	Travel	23.21	1	1	15	5	3.2	1.3787	evaluable
cambio_decision	neither-here-nor-there-travels-in-europe_198	198	Neither Here nor There: Travels in Europe	Travel	38.95	3	17	55	13	3.9231	1.0072	evaluable
cambio_decision	1000-places-to-see-before-you-die_1	1	1,000 Places to See Before You Die	Travel	26.08	5	6	12	3	4	1.5337	evaluable
duplicado	the-secret-garden_413	413	The Secret Garden	Classics	15.08	4	12	1625	109	3.9541	2.6221	evaluable
duplicado	the-metamorphosis_409	409	The Metamorphosis	Classics	28.58	1	3	6	5	3.2	1.1197	evaluable
duplicado	the-pilgrims-progress_353	353	The Pilgrim's Progress	Classics	50.26	2	12	820	20	4.35	0.8655	evaluable
duplicado	the-hound-of-the-baskervilles-sherlock-holmes-5_348	348	The Hound of the Baskervilles (Sherlock Holmes #5)	Classics	14.82	2	8	1920	63	4.0159	2.7098	evaluable
duplicado	little-women-little-women-1_331	331	Little Women (Little Women #1)	Classics	28.07	4	8	1958	129	4.062	1.4471	evaluable
duplicado	gone-with-the-wind_324	324	Gone with the Wind	Classics	32.49	3	4	370	53	3.7358	1.1498	evaluable
duplicado	candide_316	316	Candide	Classics	58.63	3	6	1142	92	3.9783	0.6785	evaluable
duplicado	animal-farm_313	313	Animal Farm	Classics	57.22	3	3	667	620	4.171	0.7289	evaluable
duplicado	wuthering-heights_307	307	Wuthering Heights	Classics	17.73	3	7	2940	312	4.1026	2.3139	evaluable
duplicado	the-picture-of-dorian-gray_270	270	The Picture of Dorian Gray	Classics	29.7	2	10	3044	141	4.1702	1.4041	evaluable
duplicado	the-complete-stories-and-poems-the-works-of-edgar-allan-poe-cameo-edition_238	238	The Complete Stories and Poems (The Works of Edgar Allan Poe [Cameo Edition])	Classics	26.78	4	\N	\N	\N	\N	\N	sin_coincidencia
duplicado	beowulf_126	126	Beowulf	Classics	38.35	2	17	134	78	3.7308	0.9728	evaluable
duplicado	and-then-there-were-none_119	119	And Then There Were None	Classics	35.01	2	11	228	192	4.2188	1.205	evaluable
duplicado	the-story-of-hong-gildong_84	84	The Story of Hong Gildong	Classics	43.19	4	1	1	0	\N	\N	sin_valoracion
duplicado	the-little-prince_72	72	The Little Prince	Classics	45.42	2	9	9	3	4.3333	0.9541	evaluable
duplicado	sense-and-sensibility_49	49	Sense and Sensibility	Classics	37.46	1	6	2112	66	4.0152	1.0719	evaluable
duplicado	of-mice-and-men_37	37	Of Mice and Men	Classics	47.11	2	6	305	314	3.9936	0.8477	evaluable
duplicado	emma_17	17	Emma	Classics	32.93	2	5	2287	72	3.9306	1.1936	evaluable
duplicado	alice-in-wonderland-alices-adventures-in-wonderland-1_5	5	Alice in Wonderland (Alice's Adventures in Wonderland #1)	Classics	55.53	1	7	75	3	3.6667	0.6603	evaluable
duplicado	sharp-objects_997	997	Sharp Objects	Mystery	47.82	4	3	37	36	3.8056	0.7958	evaluable
duplicado	in-a-dark-dark-wood_963	963	In a Dark, Dark Wood	Mystery	19.63	1	15	32	19	3.4211	1.7428	evaluable
duplicado	the-past-never-ends_942	942	The Past Never Ends	Mystery	56.5	4	1	2	0	\N	\N	sin_valoracion
duplicado	a-murder-in-time_877	877	A Murder in Time	Mystery	16.64	1	1	5	2	5	3.0048	evaluable
duplicado	the-murder-of-roger-ackroyd-hercule-poirot-4_852	852	The Murder of Roger Ackroyd (Hercule Poirot #4)	Mystery	44.1	4	7	228	86	4.2326	0.9598	evaluable
duplicado	the-last-mile-amos-decker-2_754	754	The Last Mile (Amos Decker #2)	Mystery	54.21	2	13	36	8	4.25	0.784	evaluable
duplicado	that-darkness-gardiner-and-renner-1_743	743	That Darkness (Gardiner and Renner #1)	Mystery	13.92	1	1	1	0	\N	\N	sin_valoracion
duplicado	tastes-like-fear-di-marnie-rome-3_742	742	Tastes Like Fear (DI Marnie Rome #3)	Mystery	10.69	1	2	3	2	5	4.6773	evaluable
duplicado	a-time-of-torment-charlie-parker-14_657	657	A Time of Torment (Charlie Parker #14)	Mystery	48.35	5	1	17	3	3.6667	0.7584	evaluable
duplicado	a-study-in-scarlet-sherlock-holmes-1_656	656	A Study in Scarlet (Sherlock Holmes #1)	Mystery	16.73	2	9	1460	126	3.9921	2.3862	evaluable
duplicado	poisonous-max-revere-novels-3_627	627	Poisonous (Max Revere Novels #3)	Mystery	26.8	3	\N	\N	\N	\N	\N	sin_coincidencia
duplicado	murder-at-the-42nd-street-library-raymond-ambler-1_624	624	Murder at the 42nd Street Library (Raymond Ambler #1)	Mystery	54.36	4	2	3	0	\N	\N	sin_valoracion
duplicado	most-wanted_623	623	Most Wanted	Mystery	35.28	3	3	6	3	3.6667	1.0393	evaluable
duplicado	hide-away-eve-duncan-20_620	620	Hide Away (Eve Duncan #20)	Mystery	11.84	1	8	12	1	1	0.8446	evaluable
duplicado	boar-island-anna-pigeon-19_613	613	Boar Island (Anna Pigeon #19)	Mystery	59.48	3	3	9	1	4	0.6725	evaluable
duplicado	the-widow_609	609	The Widow	Mystery	27.26	2	1	17	5	3.2	1.1739	evaluable
duplicado	playing-with-fire_602	602	Playing with Fire	Mystery	13.71	3	16	97	16	4.125	3.0088	evaluable
duplicado	what-happened-on-beale-street-secrets-of-the-south-mysteries-2_506	506	What Happened on Beale Street (Secrets of the South Mysteries #2)	Mystery	25.37	5	3	3	1	4	1.5767	evaluable
duplicado	the-bachelor-girls-guide-to-murder-herringford-and-watts-mysteries-1_491	491	The Bachelor Girl's Guide to Murder (Herringford and Watts Mysteries #1)	Mystery	52.3	5	1	1	0	\N	\N	sin_valoracion
duplicado	delivering-the-truth-quaker-midwife-mystery-1_464	464	Delivering the Truth (Quaker Midwife Mystery #1)	Mystery	20.89	4	2	6	0	\N	\N	sin_valoracion
duplicado	the-mysterious-affair-at-styles-hercule-poirot-1_452	452	The Mysterious Affair at Styles (Hercule Poirot #1)	Mystery	24.8	4	4	1094	93	4.0538	1.6346	evaluable
duplicado	in-the-woods-dublin-murder-squad-1_433	433	In the Woods (Dublin Murder Squad #1)	Mystery	38.38	2	1	21	20	3.65	0.951	evaluable
duplicado	the-silkworm-cormoran-strike-2_280	280	The Silkworm (Cormoran Strike #2)	Mystery	23.05	5	9	33	29	3.8966	1.6905	evaluable
duplicado	the-exiled_247	247	The Exiled	Mystery	43.45	3	1	11	1	4	0.9206	evaluable
duplicado	the-cuckoos-calling-cormoran-strike-1_239	239	The Cuckoo's Calling (Cormoran Strike #1)	Mystery	19.21	1	3	30	33	3.7879	1.9718	evaluable
duplicado	extreme-prey-lucas-davenport-26_154	154	Extreme Prey (Lucas Davenport #26)	Mystery	25.4	3	2	9	4	4.25	1.6732	evaluable
duplicado	career-of-evil-cormoran-strike-3_137	137	Career of Evil (Cormoran Strike #3)	Mystery	24.72	2	3	27	20	4.1	1.6586	evaluable
duplicado	the-no-1-ladies-detective-agency-no-1-ladies-detective-agency-1_76	76	The No. 1 Ladies' Detective Agency (No. 1 Ladies' Detective Agency #1)	Mystery	57.7	4	4	59	24	3.5	0.6066	evaluable
duplicado	the-girl-you-lost_66	66	The Girl You Lost	Mystery	12.29	5	1	1	0	\N	\N	sin_valoracion
duplicado	the-girl-in-the-ice-dci-erika-foster-1_65	65	The Girl In The Ice (DCI Erika Foster #1)	Mystery	15.85	3	4	10	3	3	1.8927	evaluable
duplicado	blood-defense-samantha-brinkman-1_8	8	Blood Defense (Samantha Brinkman #1)	Mystery	20.3	3	1	3	0	\N	\N	sin_valoracion
duplicado	1st-to-die-womens-murder-club-1_2	2	1st to Die (Women's Murder Club #1)	Mystery	53.98	1	2	68	31	4.0968	0.7589	evaluable
duplicado	its-only-the-himalayas_981	981	It's Only the Himalayas	Travel	45.17	2	1	1	0	\N	\N	sin_valoracion
duplicado	full-moon-over-noahs-ark-an-odyssey-to-mount-ararat-and-beyond_811	811	Full Moon over Noah’s Ark: An Odyssey to Mount Ararat and Beyond	Travel	49.43	4	2	6	0	\N	\N	sin_valoracion
duplicado	see-america-a-celebration-of-our-national-parks-treasured-sites_732	732	See America: A Celebration of Our National Parks & Treasured Sites	Travel	48.87	3	\N	\N	\N	\N	\N	sin_coincidencia
duplicado	vagabonding-an-uncommon-guide-to-the-art-of-long-term-world-travel_552	552	Vagabonding: An Uncommon Guide to the Art of Long-Term World Travel	Travel	36.94	2	1	3	11	3.7273	1.009	evaluable
duplicado	under-the-tuscan-sun_504	504	Under the Tuscan Sun	Travel	37.33	3	10	22	3	4	1.0715	evaluable
duplicado	a-summer-in-europe_458	458	A Summer In Europe	Travel	44.34	2	2	4	1	5	1.1276	evaluable
duplicado	the-great-railway-bazaar_446	446	The Great Railway Bazaar	Travel	30.54	1	3	37	4	3.75	1.2279	evaluable
duplicado	a-year-in-provence-provence-1_421	421	A Year in Provence (Provence #1)	Travel	56.88	4	8	22	10	4.1	0.7208	evaluable
duplicado	the-road-to-little-dribbling-adventures-of-an-american-in-britain-notes-from-a-small-island-2_277	277	The Road to Little Dribbling: Adventures of an American in Britain (Notes From a Small Island #2)	Travel	23.21	1	1	15	5	3.2	1.3787	evaluable
duplicado	neither-here-nor-there-travels-in-europe_198	198	Neither Here nor There: Travels in Europe	Travel	38.95	3	17	55	13	3.9231	1.0072	evaluable
duplicado	1000-places-to-see-before-you-die_1	1	1,000 Places to See Before You Die	Travel	26.08	5	6	12	3	4	1.5337	evaluable
\.


--
-- Name: libros_escenario libros_escenario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.libros_escenario
    ADD CONSTRAINT libros_escenario_pkey PRIMARY KEY (escenario, book_id);


--
-- PostgreSQL database dump complete
--

\unrestrict gIHhZRE7NSV4OWpT3ngaEmNONOU2cyGViTXw2oQdcaYjy8IjddigaZ4P8LSZipg

