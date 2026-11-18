package org.testcharm.jfactory.test;

import io.cucumber.java.Before;

import javax.persistence.EntityManager;
import javax.persistence.EntityTransaction;

public class DatabaseCleaner {

    @Before
    public void clean() {
        EntityManager entityManager = EntityFactory.entityManager();
        EntityTransaction transaction = entityManager.getTransaction();
        transaction.begin();
        entityManager.createNativeQuery("SET REFERENTIAL_INTEGRITY FALSE").executeUpdate();
        entityManager.getMetamodel().getEntities()
                .forEach(entity -> entityManager.createQuery("delete from " + entity.getName()).executeUpdate());
        entityManager.createNativeQuery("SET REFERENTIAL_INTEGRITY TRUE").executeUpdate();
        transaction.commit();
    }
}
