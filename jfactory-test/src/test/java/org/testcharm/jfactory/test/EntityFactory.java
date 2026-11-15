package org.testcharm.jfactory.test;

import org.testcharm.jfactory.JFactory;
import org.testcharm.jfactory.Spec;
import org.testcharm.jfactory.repo.JPADataRepository;
import org.testcharm.util.Classes;

import javax.persistence.EntityManager;
import javax.persistence.Id;
import javax.persistence.Persistence;

public class EntityFactory extends JFactory {
    private static final EntityManager ENTITY_MANAGER =
            Persistence.createEntityManagerFactory("jfactory-test").createEntityManager();

    public EntityFactory() {
        super(new JPADataRepository(ENTITY_MANAGER));
        ignoreDefaultValue(propertyWriter -> propertyWriter.getAnnotation(Id.class) != null);
        Classes.subTypesOf(Spec.class, "org.testcharm.jfactory.test").forEach(this::register);
    }

    public static EntityManager entityManager() {
        return ENTITY_MANAGER;
    }
}
